// Chạy ngầm trong máy ảo Windows của LinOffice, giữ UniKey cùng chế độ V/E với bộ gõ trên Ubuntu.
// Hai bên dùng chung file ~/.config/unikey-vn/mode (một chữ "V" hoặc "E"), LinOffice đã chia sẻ sẵn
// thư mục nhà thành \\tsclient\home. Bên nào đổi sau thì bên kia theo; lúc mới nối thì theo Ubuntu.
//
// UniKey không có giao diện cho chương trình khác, nên phần này dựa vào đúng bản 4.6 RC2 64-bit:
//   đọc  biến trạng thái trong bộ nhớ của UniKeyNT.exe (con trỏ ở RVA 0x1DC938)
//   đổi  gửi cho cửa sổ ẩn thông điệp "bấm chuột trái vào biểu tượng khay"
// Gặp bản UniKey khác thì không đụng vào gì cả.
using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading;

static class UniKeySync {
    const string ModeFile = @"\\tsclient\home\.config\unikey-vn\mode";
    const string KnownSha256 = "B732B1C198E7B0EBFCB0EF2F5D99F1888B5900460C1FA36EA27D47E8386684B1";
    const long StatePointer = 0x1DC938;
    const uint TrayMessage = 0x401, LeftClick = 0x201;

    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string cls, string title);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out int pid);
    [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr h, uint m, IntPtr w, IntPtr l, uint flags, uint ms, out IntPtr r);
    [DllImport("kernel32.dll")] static extern bool ReadProcessMemory(IntPtr p, IntPtr addr, byte[] buf, IntPtr n, out IntPtr read);

    static Process unikey;      // null: chưa có, hoặc không phải bản đã biết
    static int seenPid;
    static IntPtr window;

    static bool Attach() {
        window = FindWindow("UniKey MainWnd", null);
        if (window == IntPtr.Zero) return false;
        int pid;
        GetWindowThreadProcessId(window, out pid);
        if (pid != seenPid) {
            if (unikey != null) unikey.Dispose();
            unikey = null;
            Process p = Process.GetProcessById(pid);
            using (var sha = System.Security.Cryptography.SHA256.Create())
            using (var f = File.OpenRead(p.MainModule.FileName))
                if (BitConverter.ToString(sha.ComputeHash(f)).Replace("-", "") == KnownSha256) unikey = p;
            seenPid = pid;
        }
        return unikey != null;
    }

    static byte[] Peek(long addr, int n) {
        var b = new byte[n];
        IntPtr got;
        return ReadProcessMemory(unikey.Handle, new IntPtr(addr), b, new IntPtr(n), out got) && got.ToInt64() == n ? b : null;
    }
    // 'V', 'E', hoặc '\0' nếu chưa đọc được.
    static char ReadUniKey() {
        byte[] p = Peek(unikey.MainModule.BaseAddress.ToInt64() + StatePointer, 8);
        if (p == null || BitConverter.ToInt64(p, 0) == 0) return '\0';
        byte[] v = Peek(BitConverter.ToInt64(p, 0), 4);
        return v == null ? '\0' : BitConverter.ToInt32(v, 0) != 0 ? 'V' : 'E';
    }
    static void ToggleUniKey() {
        IntPtr r;
        SendMessageTimeout(window, TrayMessage, IntPtr.Zero, new IntPtr(LeftClick), 2, 500, out r);
    }

    static char ReadFile() {
        using (var f = new FileStream(ModeFile, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) {
            int c = f.ReadByte();
            return c == 'V' || c == 'E' ? (char)c : '\0';
        }
    }
    static void WriteFile(char mode) {   // đè đúng một byte, để không lúc nào file bị rỗng
        using (var f = new FileStream(ModeFile, FileMode.Open, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete))
            f.WriteByte((byte)mode);
    }

    static void Main() {
        bool first;
        using (var only = new Mutex(true, @"Local\UniKeySync", out first)) {
            if (!first) return;
            char agreed = '\0';   // chế độ hai bên thống nhất lần cuối; '\0' = mới nối, theo Ubuntu
            while (true) {
                int wait = 100;
                try {
                    if (!Attach()) { agreed = '\0'; wait = 1000; }
                    else {
                        char linux = ReadFile(), windows = ReadUniKey();
                        if (linux == '\0' || windows == '\0') wait = 300;
                        else if (linux == windows) agreed = linux;
                        else if (linux == agreed) { WriteFile(windows); agreed = windows; }
                        else { ToggleUniKey(); if (ReadUniKey() == linux) agreed = linux; else wait = 500; }
                    }
                } catch (Exception) {   // mất kết nối RDP, UniKey vừa tắt...
                    agreed = '\0'; seenPid = 0; wait = 1000;
                }
                Thread.Sleep(wait);
            }
        }
    }
}
