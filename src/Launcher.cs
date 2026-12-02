using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("Japan VPN")]
[assembly: AssemblyProduct("Japan VPN")]
[assembly: AssemblyVersion("1.0.0.0")]

static class Program
{
    [STAThread]
    static void Main()
    {
        try
        {
            string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "JapanVPN");
            Directory.CreateDirectory(dir);
            string ps1 = Extract("app.ps1", dir);
            string ico = Extract("icon.ico", dir);
            var psi = new ProcessStartInfo("powershell.exe",
                "-NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" + ps1 + "\" -AppIcon \"" + ico + "\"");
            psi.UseShellExecute = false;
            psi.CreateNoWindow = true;
            Process.Start(psi);
        }
        catch (Exception ex)
        {
            MessageBox.Show("Japan VPN 無法啟動：\n" + ex.Message, "Japan VPN", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    static string Extract(string name, string dir)
    {
        string path = Path.Combine(dir, name);
        byte[] data;
        using (Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream(name))
        using (var ms = new MemoryStream())
        {
            s.CopyTo(ms);
            data = ms.ToArray();
        }
        if (!File.Exists(path) || !Same(File.ReadAllBytes(path), data))
            File.WriteAllBytes(path, data);
        return path;
    }

    static bool Same(byte[] a, byte[] b)
    {
        if (a.Length != b.Length) return false;
        for (int i = 0; i < a.Length; i++) if (a[i] != b[i]) return false;
        return true;
    }
}
