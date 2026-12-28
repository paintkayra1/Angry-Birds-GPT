using Microsoft.Web.WebView2.WinForms;
using System;
using System.IO;
using System.Windows.Forms;

namespace AngryBirdsGPT;
public sealed class GameWindow : Form
{
    private readonly WebView2 game = new();
    public GameWindow()
    {
        Text = "Angry Birds GPT";
        WindowState = FormWindowState.Maximized;
        FormBorderStyle = FormBorderStyle.None;
        KeyPreview = true;
        Controls.Add(game);
        game.Dock = DockStyle.Fill;
        Shown += async (_, _) =>
        {
            await game.EnsureCoreWebView2Async();
            game.CoreWebView2.Settings.AreDefaultContextMenusEnabled = false;
            game.CoreWebView2.Settings.AreDevToolsEnabled = false;
            game.CoreWebView2.Settings.IsZoomControlEnabled = false;
            var page = Path.Combine(AppContext.BaseDirectory, "index.html");
            game.Source = new Uri(page);
        };
        KeyDown += (_, e) => { if (e.KeyCode == Keys.Escape) Close(); };
    }
}