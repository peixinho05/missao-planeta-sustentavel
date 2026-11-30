using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;
using Microsoft.Win32;

static class EcoVilleUninstall
{
    const string RegPath = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\EcoVille";

    [STAThread]
    static int Main(string[] args)
    {
        Application.EnableVisualStyles();
        bool silent = false;
        string customDesktop = null;
        string customStartMenu = null;
        bool skipReg = false;

        foreach (string a in args)
        {
            if (a.Equals("/S", StringComparison.OrdinalIgnoreCase)) silent = true;
            else if (a.Equals("/NOREG", StringComparison.OrdinalIgnoreCase)) skipReg = true;
            else if (a.StartsWith("/DESKTOP=", StringComparison.OrdinalIgnoreCase)) customDesktop = a.Substring(9).Trim('"');
            else if (a.StartsWith("/STARTMENU=", StringComparison.OrdinalIgnoreCase)) customStartMenu = a.Substring(11).Trim('"');
        }

        if (!silent)
        {
            var res = MessageBox.Show(
                "Deseja desinstalar Missão Planeta Sustentável (EcoVille) deste computador?\n\nSeu progresso salvo no jogo será preservado.",
                "Desinstalar EcoVille",
                MessageBoxButtons.YesNo,
                MessageBoxIcon.Question);
            if (res != DialogResult.Yes) return 0;
        }

        string installDir = Path.GetDirectoryName(Application.ExecutablePath);
        string desktopDir = customDesktop ?? Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory);
        string startDir = customStartMenu ?? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), "Missão Planeta Sustentável");

        try
        {
            string desktopLnk = Path.Combine(desktopDir, "EcoVille - Missão Planeta Sustentável.lnk");
            if (File.Exists(desktopLnk)) File.Delete(desktopLnk);
        }
        catch { }

        try
        {
            if (Directory.Exists(startDir)) Directory.Delete(startDir, true);
        }
        catch { }

        if (!skipReg)
        {
            try { Registry.CurrentUser.DeleteSubKeyTree(RegPath, false); } catch { }
        }

        foreach (string f in new[] { "EcoVille.exe", "Como-jogar.txt", "EcoVille.ico" })
        {
            try
            {
                string p = Path.Combine(installDir, f);
                if (File.Exists(p)) File.Delete(p);
            }
            catch { }
        }

        if (!silent)
        {
            MessageBox.Show(
                "Missão Planeta Sustentável (EcoVille) foi removido com sucesso.",
                "Desinstalação concluída",
                MessageBoxButtons.OK,
                MessageBoxIcon.Information);
        }

        try
        {
            var psi = new ProcessStartInfo("cmd.exe", "/c ping 127.0.0.1 -n 2 > nul & rd /s /q \"" + installDir + "\"");
            psi.WindowStyle = ProcessWindowStyle.Hidden;
            psi.CreateNoWindow = true;
            Process.Start(psi);
        }
        catch { }

        return 0;
    }
}
