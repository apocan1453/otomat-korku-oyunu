// Otomat paketi: içindeki oyunu ilk açılışta %LOCALAPPDATA%\Otomat\oyun-<özet> klasörüne kayıpsız açar, sonra çalıştırır.
// Aynı kaynak "/paketle girdi cikti" ile sıkıştırmayı da yapar. Sıkıştırma: Windows'un kendi LZMS'i (cabinet.dll).
using System; using System.Diagnostics; using System.Drawing; using System.IO; using System.Reflection; using System.Runtime.InteropServices; using System.Security.Cryptography; using System.Threading; using System.Windows.Forms;
[assembly: AssemblyTitle("Otomat")] [assembly: AssemblyProduct("Otomat")] [assembly: AssemblyFileVersion("2.1.0.0")] [assembly: AssemblyVersion("2.1.0.0")]
static class Baslat {
    const uint LZMS = 5;
    [DllImport("cabinet.dll", SetLastError = true)] static extern bool CreateCompressor(uint a, IntPtr r, out IntPtr h);
    [DllImport("cabinet.dll", SetLastError = true)] static extern bool Compress(IntPtr h, byte[] g, IntPtr gn, byte[] c, IntPtr cn, out IntPtr n);
    [DllImport("cabinet.dll", SetLastError = true)] static extern bool CreateDecompressor(uint a, IntPtr r, out IntPtr h);
    [DllImport("cabinet.dll", SetLastError = true)] static extern bool Decompress(IntPtr h, byte[] g, IntPtr gn, byte[] c, IntPtr cn, out IntPtr n);
    [DllImport("cabinet.dll")] static extern bool CloseDecompressor(IntPtr h);
    static string Ozet(byte[] b) { using (var s = SHA256.Create()) return BitConverter.ToString(s.ComputeHash(b)).Replace("-", "").ToLowerInvariant(); }

    [STAThread] static int Main(string[] a) {
        if (a.Length == 3 && a[0] == "/paketle") return Paketle(a[1], a[2]);
        try {
            string ust; long boy; byte[] bas = new byte[72];
            using (var s = Assembly.GetExecutingAssembly().GetManifestResourceStream("oyun")) { Oku(s, bas); }
            ust = System.Text.Encoding.ASCII.GetString(bas, 0, 64); boy = BitConverter.ToInt64(bas, 64);
            string kok = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Otomat"), klasor = Path.Combine(kok, "oyun-" + ust.Substring(0, 12)), exe = Path.Combine(klasor, "Otomat.exe");
            using (var m = new Mutex(false, "Otomat-paket-" + ust.Substring(0, 12))) {
                try { m.WaitOne(); } catch (AbandonedMutexException) { }
                try { if (!File.Exists(exe) || new FileInfo(exe).Length != boy) Ac(kok, klasor, exe, ust, boy); } finally { m.ReleaseMutex(); }
            }
            var p = new ProcessStartInfo(exe) { UseShellExecute = false, WorkingDirectory = klasor }; for (int i = 0; i < a.Length; i++) p.Arguments += (i > 0 ? " " : "") + "\"" + a[i].Replace("\"", "\\\"") + "\"";
            Process.Start(p); return 0;
        } catch (Exception e) { MessageBox.Show("Oyun açılamadı: " + e.Message + "\n\nDiskte en az 200 MB boş yer olduğundan emin ol.", "Otomat", MessageBoxButtons.OK, MessageBoxIcon.Error); return 1; }
    }
    static void Oku(Stream s, byte[] b) { int n = 0; while (n < b.Length) { int k = s.Read(b, n, b.Length - n); if (k <= 0) throw new EndOfStreamException(); n += k; } }

    static void Ac(string kok, string klasor, string exe, string ust, long boy) {
        var f = new Form { Text = "Otomat", FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.CenterScreen, ClientSize = new Size(380, 110), BackColor = Color.Black, ShowInTaskbar = true, Icon = Icon.ExtractAssociatedIcon(Assembly.GetExecutingAssembly().Location) };
        f.Controls.Add(new Label { Text = "Otomat hazırlanıyor…\nYalnızca ilk açılışta, birkaç saniye sürer.", ForeColor = Color.FromArgb(224, 162, 74), Font = new Font("Segoe UI", 11), Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleCenter });
        Exception hata = null;
        var t = new Thread(() => {
            try {
                byte[] g; using (var s = Assembly.GetExecutingAssembly().GetManifestResourceStream("oyun")) { s.Position = 72; g = new byte[s.Length - 72]; Oku(s, g); }
                var c = new byte[boy]; IntPtr h, n; if (!CreateDecompressor(LZMS, IntPtr.Zero, out h) || !Decompress(h, g, (IntPtr)g.Length, c, (IntPtr)c.Length, out n) || n.ToInt64() != boy) throw new InvalidDataException("paket açılamadı"); CloseDecompressor(h);
                if (Ozet(c) != ust) throw new InvalidDataException("paket bozuk, yeniden indir"); // bit bit aynı mı
                Directory.CreateDirectory(klasor); string gecici = exe + "." + Process.GetCurrentProcess().Id + ".tmp"; File.WriteAllBytes(gecici, c); if (File.Exists(exe)) File.Delete(exe); File.Move(gecici, exe);
                foreach (var d in Directory.GetDirectories(kok, "oyun-*")) if (d != klasor && File.Exists(Path.Combine(d, "Otomat.exe"))) { try { File.Delete(Path.Combine(d, "Otomat.exe")); Directory.Delete(d); } catch { } } // önceki sürümün açılmış kopyası
            } catch (Exception e) { hata = e; }
            f.BeginInvoke((Action)f.Close);
        });
        f.Shown += (o, e) => t.Start(); Application.Run(f); t.Join(); if (hata != null) throw hata;
    }

    static int Paketle(string g, string c) {
        var b = File.ReadAllBytes(g); var y = new byte[b.Length]; IntPtr h, n; if (!CreateCompressor(LZMS, IntPtr.Zero, out h) || !Compress(h, b, (IntPtr)b.Length, y, (IntPtr)y.Length, out n)) return Marshal.GetLastWin32Error();
        using (var s = File.Create(c)) { s.Write(System.Text.Encoding.ASCII.GetBytes(Ozet(b)), 0, 64); s.Write(BitConverter.GetBytes((long)b.Length), 0, 8); s.Write(y, 0, (int)n); } return 0;
    }
}
