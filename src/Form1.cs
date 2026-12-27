using System;
using System.IO;
using System.Drawing;
using System.Diagnostics;
using System.Threading.Tasks;
using System.Windows.Forms;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

namespace photopea_launcher;

public partial class Form1 : Form
{
    private readonly WebView2 webView;
    private Process? sparkProcess;

    public Form1()
    {
        InitializeComponent();

        Text = "Photopea";
        Width = 1366;
        Height = 850;
        StartPosition = FormStartPosition.CenterScreen;
        BackColor = Color.FromArgb(40, 40, 50);

        string iconPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "photopea.ico");
        if (File.Exists(iconPath))
        {
            try { Icon = new Icon(iconPath); } catch { }
        }

        webView = new WebView2
        {
            Dock = DockStyle.Fill,
            DefaultBackgroundColor = Color.FromArgb(40, 40, 50)
        };
        Controls.Add(webView);

        Load += Form1_Load;
        FormClosed += Form1_FormClosed;
    }

    private async void Form1_Load(object? sender, EventArgs e)
    {
        try
        {
            string baseDir = AppDomain.CurrentDomain.BaseDirectory;
            string sparkExe = Path.Combine(baseDir, "spark.exe");

            if (!File.Exists(sparkExe))
            {
                MessageBox.Show($"Nie znaleziono spark.exe w folderze: {baseDir}", "Photopea Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            int port = Random.Shared.Next(30000, 62767);

            var psi = new ProcessStartInfo
            {
                FileName = sparkExe,
                Arguments = $"-address 127.0.0.1 -port {port}",
                WorkingDirectory = baseDir,
                CreateNoWindow = true,
                UseShellExecute = false,
                WindowStyle = ProcessWindowStyle.Hidden
            };
            sparkProcess = Process.Start(psi);

            string userDataFolder = Path.Combine(Path.GetTempPath(), "Photopea_App_Profile");
            var env = await CoreWebView2Environment.CreateAsync(null, userDataFolder);
            await webView.EnsureCoreWebView2Async(env);

            webView.CoreWebView2.Settings.IsStatusBarEnabled = false;
            webView.CoreWebView2.Settings.AreDevToolsEnabled = false;

            // Odczekanie 250ms na zbindowanie portu
            await Task.Delay(250);

            webView.CoreWebView2.Navigate($"http://127.0.0.1:{port}/#");
        }
        catch (Exception ex)
        {
            MessageBox.Show($"Blad uruchamiania: {ex.Message}", "Photopea Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    private void Form1_FormClosed(object? sender, FormClosedEventArgs e)
    {
        try
        {
            if (sparkProcess != null && !sparkProcess.HasExited)
            {
                sparkProcess.Kill();
            }
        }
        catch { }
    }
}
