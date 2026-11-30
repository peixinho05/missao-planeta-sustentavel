using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Threading.Tasks;
using System.Windows.Forms;
using Microsoft.Win32;

public class SetupForm : Form
{
    const string AppName = "Missão Planeta Sustentável (EcoVille)";
    const string AppVersion = "1.0";
    const string RegPath = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\EcoVille";

    TextBox txtDir;
    CheckBox chkDesktop;
    CheckBox chkStartMenu;
    CheckBox chkLaunch;
    ProgressBar progress;
    Label lblStatus;
    Button btnInstall;
    Button btnCancel;
    Button btnBrowse;

    public SetupForm(string defaultDir)
    {
        Text = "Instalar " + AppName;
        ClientSize = new Size(500, 390);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        StartPosition = FormStartPosition.CenterScreen;
        BackColor = Color.FromArgb(255, 250, 240);
        Font = new Font("Segoe UI", 9.5f);

        try
        {
            Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        }
        catch { }

        var header = new Panel
        {
            Dock = DockStyle.Top,
            Height = 82,
            BackColor = Color.FromArgb(40, 135, 98)
        };
        Controls.Add(header);

        header.Controls.Add(new Label
        {
            Text = "MISSÃO PLANETA SUSTENTÁVEL",
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 14f, FontStyle.Bold),
            Location = new Point(22, 16),
            AutoSize = true
        });
        header.Controls.Add(new Label
        {
            Text = "Instalador para Windows • EcoVille (sem senha de administrador)",
            ForeColor = Color.FromArgb(228, 248, 238),
            Font = new Font("Segoe UI", 9.5f),
            Location = new Point(24, 48),
            AutoSize = true
        });

        Controls.Add(new Label
        {
            Text = "Pasta de instalação:",
            ForeColor = Color.FromArgb(30, 65, 54),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
            Location = new Point(24, 102),
            AutoSize = true
        });

        txtDir = new TextBox
        {
            Text = defaultDir,
            Location = new Point(24, 126),
            Size = new Size(352, 26)
        };
        Controls.Add(txtDir);

        btnBrowse = new Button
        {
            Text = "Alterar...",
            Location = new Point(384, 125),
            Size = new Size(92, 28),
            BackColor = Color.FromArgb(245, 238, 224),
            FlatStyle = FlatStyle.Flat
        };
        btnBrowse.FlatAppearance.BorderColor = Color.FromArgb(196, 178, 146);
        btnBrowse.Click += (s, e) =>
        {
            using (var dlg = new FolderBrowserDialog())
            {
                dlg.Description = "Escolha a pasta para instalar EcoVille";
                dlg.SelectedPath = txtDir.Text;
                if (dlg.ShowDialog() == DialogResult.OK)
                    txtDir.Text = Path.Combine(dlg.SelectedPath, "EcoVille");
            }
        };
        Controls.Add(btnBrowse);

        chkDesktop = new CheckBox
        {
            Text = "Criar atalho na Área de Trabalho",
            Checked = true,
            ForeColor = Color.FromArgb(34, 66, 56),
            Location = new Point(26, 170),
            AutoSize = true
        };
        Controls.Add(chkDesktop);

        chkStartMenu = new CheckBox
        {
            Text = "Criar atalho no Menu Iniciar",
            Checked = true,
            ForeColor = Color.FromArgb(34, 66, 56),
            Location = new Point(26, 198),
            AutoSize = true
        };
        Controls.Add(chkStartMenu);

        chkLaunch = new CheckBox
        {
            Text = "Abrir EcoVille automaticamente ao concluir",
            Checked = true,
            ForeColor = Color.FromArgb(34, 66, 56),
            Location = new Point(26, 226),
            AutoSize = true
        };
        Controls.Add(chkLaunch);

        progress = new ProgressBar
        {
            Location = new Point(24, 268),
            Size = new Size(452, 22),
            Minimum = 0,
            Maximum = 100
        };
        Controls.Add(progress);

        lblStatus = new Label
        {
            Text = "Pronto para instalar. Todos os recursos estão incluídos (funciona offline).",
            ForeColor = Color.FromArgb(72, 104, 92),
            Location = new Point(24, 298),
            Size = new Size(452, 22)
        };
        Controls.Add(lblStatus);

        btnInstall = new Button
        {
            Text = "Instalar agora",
            Location = new Point(256, 334),
            Size = new Size(124, 36),
            BackColor = Color.FromArgb(40, 135, 98),
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 10f, FontStyle.Bold),
            FlatStyle = FlatStyle.Flat
        };
        btnInstall.FlatAppearance.BorderColor = Color.FromArgb(26, 98, 70);
        btnInstall.Click += async (s, e) => await RunGuiInstall();
        Controls.Add(btnInstall);

        btnCancel = new Button
        {
            Text = "Cancelar",
            Location = new Point(388, 334),
            Size = new Size(88, 36),
            BackColor = Color.FromArgb(245, 238, 224),
            ForeColor = Color.FromArgb(72, 58, 40),
            FlatStyle = FlatStyle.Flat
        };
        btnCancel.FlatAppearance.BorderColor = Color.FromArgb(196, 178, 146);
        btnCancel.Click += (s, e) => Close();
        Controls.Add(btnCancel);

        AcceptButton = btnInstall;
        CancelButton = btnCancel;
    }

    async Task RunGuiInstall()
    {
        string targetDir = txtDir.Text.Trim();
        if (string.IsNullOrEmpty(targetDir))
        {
            MessageBox.Show("Informe uma pasta de destino válida.", Text, MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }
        btnInstall.Enabled = false;
        btnBrowse.Enabled = false;
        txtDir.Enabled = false;
        chkDesktop.Enabled = false;
        chkStartMenu.Enabled = false;
        lblStatus.Text = "Extraindo arquivos do jogo...";
        progress.Value = 20;

        bool doDesktop = chkDesktop.Checked;
        bool doStart = chkStartMenu.Checked;
        bool doLaunch = chkLaunch.Checked;

        try
        {
            await Task.Run(() => PerformInstall(targetDir, doDesktop, doStart, null, null, false, p =>
            {
                BeginInvoke((Action)(() => progress.Value = Math.Min(100, Math.Max(0, p))));
            }));
            progress.Value = 100;
            lblStatus.Text = "Instalação concluída com sucesso!";

            if (doLaunch)
            {
                string gameExe = Path.Combine(targetDir, "EcoVille.exe");
                if (File.Exists(gameExe))
                {
                    Process.Start(new ProcessStartInfo(gameExe) { WorkingDirectory = targetDir });
                }
            }
            else
            {
                MessageBox.Show("EcoVille foi instalado com sucesso em:\n" + targetDir, "Instalação concluída", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            Close();
        }
        catch (Exception ex)
        {
            btnInstall.Enabled = true;
            btnBrowse.Enabled = true;
            txtDir.Enabled = true;
            lblStatus.Text = "Erro durante a instalação.";
            MessageBox.Show("Não foi possível concluir a instalação:\n" + ex.Message, "Erro na instalação", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    public static void PerformInstall(
        string targetDir,
        bool createDesktop,
        bool createStartMenu,
        string customDesktopDir,
        string customStartMenuDir,
        bool skipRegistry,
        Action<int> reportProgress)
    {
        Directory.CreateDirectory(targetDir);
        using (Stream stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("payload.zip"))
        {
            if (stream == null) throw new InvalidOperationException("Pacote interno do jogo não encontrado.");
            using (var archive = new ZipArchive(stream, ZipArchiveMode.Read))
            {
                int total = Math.Max(1, archive.Entries.Count);
                int idx = 0;
                foreach (var entry in archive.Entries)
                {
                    if (string.IsNullOrEmpty(entry.Name)) continue;
                    string destPath = Path.Combine(targetDir, entry.FullName);
                    string destParent = Path.GetDirectoryName(destPath);
                    if (!string.IsNullOrEmpty(destParent)) Directory.CreateDirectory(destParent);
                    entry.ExtractToFile(destPath, true);
                    idx++;
                    if (reportProgress != null) reportProgress(20 + (idx * 65 / total));
                }
            }
        }

        string gameExe = Path.Combine(targetDir, "EcoVille.exe");
        string icoPath = Path.Combine(targetDir, "EcoVille.ico");
        string guidePath = Path.Combine(targetDir, "Como-jogar.txt");
        string uninstallExe = Path.Combine(targetDir, "Desinstalar-EcoVille.exe");

        if (createDesktop)
        {
            string desktopDir = customDesktopDir ?? Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory);
            Directory.CreateDirectory(desktopDir);
            CreateShortcut(Path.Combine(desktopDir, "EcoVille - Missão Planeta Sustentável.lnk"), gameExe, targetDir, icoPath, "Jogar Missão Planeta Sustentável (EcoVille)");
        }

        if (createStartMenu)
        {
            string startDir = customStartMenuDir ?? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), "Missão Planeta Sustentável");
            Directory.CreateDirectory(startDir);
            CreateShortcut(Path.Combine(startDir, "EcoVille - Missão Planeta Sustentável.lnk"), gameExe, targetDir, icoPath, "Jogar Missão Planeta Sustentável (EcoVille)");
            if (File.Exists(guidePath))
                CreateShortcut(Path.Combine(startDir, "Como jogar.lnk"), guidePath, targetDir, null, "Instruções do jogo");
            if (File.Exists(uninstallExe))
                CreateShortcut(Path.Combine(startDir, "Desinstalar EcoVille.lnk"), uninstallExe, targetDir, icoPath, "Desinstalar EcoVille");
        }

        if (!skipRegistry)
        {
            using (var key = Registry.CurrentUser.CreateSubKey(RegPath))
            {
                if (key != null)
                {
                    key.SetValue("DisplayName", AppName);
                    key.SetValue("DisplayVersion", AppVersion);
                    key.SetValue("Publisher", "Projeto EcoVille");
                    key.SetValue("InstallLocation", targetDir);
                    key.SetValue("DisplayIcon", icoPath);
                    key.SetValue("UninstallString", "\"" + uninstallExe + "\"");
                    key.SetValue("NoModify", 1, RegistryValueKind.DWord);
                    key.SetValue("NoRepair", 1, RegistryValueKind.DWord);
                }
            }
        }
        if (reportProgress != null) reportProgress(100);
    }

    static void CreateShortcut(string shortcutPath, string targetPath, string workingDir, string iconPath, string description)
    {
        Type shellType = Type.GetTypeFromProgID("WScript.Shell");
        object shell = Activator.CreateInstance(shellType);
        object shortcut = shellType.InvokeMember("CreateShortcut", BindingFlags.InvokeMethod, null, shell, new object[] { shortcutPath });
        Type scType = shortcut.GetType();
        scType.InvokeMember("TargetPath", BindingFlags.SetProperty, null, shortcut, new object[] { targetPath });
        scType.InvokeMember("WorkingDirectory", BindingFlags.SetProperty, null, shortcut, new object[] { workingDir });
        scType.InvokeMember("Description", BindingFlags.SetProperty, null, shortcut, new object[] { description });
        if (!string.IsNullOrEmpty(iconPath) && File.Exists(iconPath))
            scType.InvokeMember("IconLocation", BindingFlags.SetProperty, null, shortcut, new object[] { iconPath + ",0" });
        scType.InvokeMember("Save", BindingFlags.InvokeMethod, null, shortcut, null);
    }

    [STAThread]
    static int Main(string[] args)
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);

        string defaultDir = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "Programs",
            "EcoVille");

        bool silent = false;
        bool skipReg = false;
        string customDir = null;
        string customDesktop = null;
        string customStartMenu = null;

        foreach (string a in args)
        {
            if (a.Equals("/S", StringComparison.OrdinalIgnoreCase)) silent = true;
            else if (a.Equals("/NOREG", StringComparison.OrdinalIgnoreCase)) skipReg = true;
            else if (a.StartsWith("/DIR=", StringComparison.OrdinalIgnoreCase)) customDir = a.Substring(5).Trim('"');
            else if (a.StartsWith("/DESKTOP=", StringComparison.OrdinalIgnoreCase)) customDesktop = a.Substring(9).Trim('"');
            else if (a.StartsWith("/STARTMENU=", StringComparison.OrdinalIgnoreCase)) customStartMenu = a.Substring(11).Trim('"');
        }

        if (silent)
        {
            try
            {
                PerformInstall(customDir ?? defaultDir, true, true, customDesktop, customStartMenu, skipReg, null);
                return 0;
            }
            catch
            {
                return 1;
            }
        }

        Application.Run(new SetupForm(customDir ?? defaultDir));
        return 0;
    }
}
