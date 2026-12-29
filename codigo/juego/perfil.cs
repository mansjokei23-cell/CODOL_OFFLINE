using System; using System.Drawing; using System.Drawing.Drawing2D; using System.Drawing.Text; using System.Text.RegularExpressions; using System.Windows.Forms;
namespace Hist {
public class Perfil : Form {
  public string Nombre = ""; public bool Todo = false; public bool Tutorial = false;
  readonly Image logo; readonly string equipo; readonly TextBox caja = new TextBox(); string sobre = "";
  static readonly Rectangle R0 = new Rectangle(30, 236, 372, 172), R1 = new Rectangle(418, 236, 372, 172), RT = new Rectangle(30, 424, 330, 26), RE = new Rectangle(478, 478, 150, 44), RS = new Rectangle(640, 478, 150, 44), RN = new Rectangle(30, 150, 760, 40);
  static readonly Color Celeste = Color.FromArgb(0, 160, 214), Verde = Color.FromArgb(126, 214, 33), Naranja = Color.FromArgb(247, 126, 18), Gris = Color.FromArgb(150, 165, 178);
  public Perfil(string rutaLogo, string nombre, bool todo, string pc) {
    equipo = pc; Todo = todo; Text = "CODOL"; FormBorderStyle = FormBorderStyle.None; StartPosition = FormStartPosition.CenterScreen; AutoScaleMode = AutoScaleMode.None; ClientSize = new Size(820, 540); BackColor = Color.FromArgb(9, 15, 22); TopMost = true; DoubleBuffered = true; KeyPreview = true;
    try { logo = Image.FromFile(rutaLogo); } catch { }
    caja.BorderStyle = BorderStyle.None; caja.BackColor = Color.FromArgb(5, 11, 17); caja.ForeColor = Color.White; caja.Font = F(24, true); caja.MaxLength = 15; caja.Text = nombre; caja.SetBounds(116, 156, 560, 30);
    caja.TextChanged += delegate { Invalidate(); }; Controls.Add(caja);
    Shown += delegate { Activate(); caja.Focus(); caja.SelectionStart = caja.Text.Length; };
    MouseMove += delegate(object s, MouseEventArgs e) { string z = Zona(e.Location); if (z != sobre) { sobre = z; Cursor = z == "" ? Cursors.Default : Cursors.Hand; Invalidate(); } };
    MouseClick += delegate(object s, MouseEventArgs e) { switch (Zona(e.Location)) { case "0": Todo = false; break; case "1": Todo = true; break; case "t": Tutorial = !Tutorial; break; case "e": Aceptar(); return; case "s": Close(); return; } Invalidate(); };
    KeyDown += delegate(object s, KeyEventArgs e) { if (e.KeyCode == Keys.Enter) { e.SuppressKeyPress = true; Aceptar(); } else if (e.KeyCode == Keys.Escape) Close(); };
  }
  bool Valido { get { return Regex.IsMatch(caja.Text.Trim(), "^[A-Za-z0-9_\\-]{3,15}$"); } }
  void Aceptar() { if (!Valido) { caja.Focus(); return; } Nombre = caja.Text.Trim(); if (Todo) Tutorial = false; DialogResult = DialogResult.OK; Close(); }
  string Zona(Point p) { if (R0.Contains(p)) return "0"; if (R1.Contains(p)) return "1"; if (!Todo && RT.Contains(p)) return "t"; if (RE.Contains(p)) return "e"; if (RS.Contains(p)) return "s"; return ""; }
  static Font F(float px, bool negrita) {
    foreach (string n in negrita ? new[] { "Bahnschrift SemiBold SemiCondensed", "Bahnschrift SemiCondensed", "Bahnschrift", "Roboto Condensed", "Arial" } : new[] { "Bahnschrift SemiCondensed", "Bahnschrift", "Roboto Condensed", "Arial" }) { try { Font f = new Font(n, px, n.Contains("SemiBold") || !negrita ? FontStyle.Regular : FontStyle.Bold, GraphicsUnit.Pixel); if (f.Name == n) return f; f.Dispose(); } catch { } }
    return new Font(FontFamily.GenericSansSerif, px, negrita ? FontStyle.Bold : FontStyle.Regular, GraphicsUnit.Pixel);
  }
  static void T(Graphics g, string s, float px, bool b, Color c, float x, float y) { using (Font f = F(px, b)) using (Brush k = new SolidBrush(c)) g.DrawString(s, f, k, x, y); }
  static void Centro(Graphics g, string s, float px, Color c, Rectangle r) { using (Font f = F(px, true)) using (Brush k = new SolidBrush(c)) using (StringFormat q = new StringFormat()) { q.Alignment = StringAlignment.Center; q.LineAlignment = StringAlignment.Center; g.DrawString(s, f, k, r, q); } }
  static void Caja(Graphics g, Rectangle r, Color a, Color b, Color borde, float w) { using (LinearGradientBrush k = new LinearGradientBrush(r, a, b, 90f)) g.FillRectangle(k, r); using (Pen p = new Pen(borde, w)) g.DrawRectangle(p, r); }
  void Tarjeta(Graphics g, Rectangle r, bool sel, bool hov, string nivel, string titulo, string[] lineas) {
    Caja(g, r, sel ? Color.FromArgb(30, 52, 66) : Color.FromArgb(18, 28, 38), Color.FromArgb(8, 14, 20), sel ? Verde : hov ? Celeste : Color.FromArgb(44, 66, 82), sel ? 2.5f : 1f);
    Rectangle n = new Rectangle(r.X + 16, r.Y + 18, 74, 74); using (Brush k = new SolidBrush(sel ? Color.White : Color.FromArgb(60, 78, 92))) g.FillRectangle(k, n);
    Centro(g, nivel, 42, Color.FromArgb(9, 15, 22), n); T(g, "NIVEL", 13, true, sel ? Verde : Gris, r.X + 32, r.Y + 97);
    T(g, titulo, 25, true, Color.White, r.X + 104, r.Y + 16); for (int i = 0; i < lineas.Length; i++) T(g, lineas[i], 16, false, sel ? Color.FromArgb(210, 224, 234) : Gris, r.X + 105, r.Y + 54 + i * 23);
    Rectangle b = new Rectangle(r.X + 16, r.Bottom - 30, r.Width - 32, 14); using (Brush k = new SolidBrush(Color.FromArgb(4, 9, 14))) g.FillRectangle(k, b);
    if (sel) using (LinearGradientBrush k = new LinearGradientBrush(b, Color.FromArgb(38, 178, 236), Color.FromArgb(0, 104, 170), 90f)) g.FillRectangle(k, b.X, b.Y, nivel == "1" ? 26 : b.Width, b.Height);
    using (Pen p = new Pen(sel ? Celeste : Color.FromArgb(44, 66, 82))) g.DrawRectangle(p, b);
  }
  protected override void OnPaint(PaintEventArgs e) {
    Graphics g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias; g.InterpolationMode = InterpolationMode.HighQualityBicubic; g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
    Rectangle t = new Rectangle(0, 0, Width - 1, Height - 1); Caja(g, t, Color.FromArgb(16, 27, 38), Color.FromArgb(6, 10, 15), Celeste, 1);
    using (Pen p = new Pen(Color.FromArgb(14, 255, 255, 255))) for (int y = 4; y < Height; y += 4) g.DrawLine(p, 1, y, Width - 2, y);
    using (Brush k = new SolidBrush(Celeste)) { g.FillRectangle(k, 0, 0, 70, 3); g.FillRectangle(k, Width - 150, 0, 70, 3); g.FillRectangle(k, 0, Height - 3, 40, 3); }
    if (logo != null) g.DrawImage(logo, new Rectangle(Width - 236, 14, 206, 99));
    T(g, "Crea tu perfil", 44, true, Color.White, 24, 26); T(g, "Elige tu nombre y c\u00F3mo quieres empezar.", 17, false, Gris, 29, 84);
    using (Pen p = new Pen(Color.FromArgb(44, 66, 82))) g.DrawLine(p, 30, 122, 790, 122);
    T(g, "Nombre de jugador", 17, false, Color.FromArgb(210, 224, 234), 28, 127);
    using (Brush k = new SolidBrush(Color.FromArgb(5, 11, 17))) g.FillRectangle(k, RN); using (Pen p = new Pen(caja.Text.Length == 0 || Valido ? Celeste : Naranja)) g.DrawRectangle(p, RN);
    using (Brush k = new SolidBrush(Color.FromArgb(18, 74, 106))) g.FillRectangle(k, RN.X + 1, RN.Y + 1, 72, RN.Height - 1); Centro(g, "ID", 24, Color.FromArgb(120, 214, 255), new Rectangle(RN.X, RN.Y, 72, RN.Height));
    T(g, caja.Text.Length > 0 && !Valido ? "De 3 a 15 letras o n\u00FAmeros, sin espacios" : caja.Text.Trim().Length + " / 15", 14, false, caja.Text.Length > 0 && !Valido ? Naranja : Gris, caja.Text.Length > 0 && !Valido ? 530 : 744, 194);
    T(g, "C\u00F3mo empezar", 17, false, Color.FromArgb(210, 224, 234), 28, 210);
    Tarjeta(g, R0, !Todo, sobre == "0", "1", "Desde cero", new[] { "Armas b\u00E1sicas y desaf\u00EDos en 0", "Ganas todo jugando", "Con las monedas de la tienda" });
    Tarjeta(g, R1, Todo, sobre == "1", "70", "Todo desbloqueado", new[] { "Todas las armas y personajes", "Tienda e inventario abiertos", "Con las monedas de la tienda" });
    if (!Todo) { Rectangle c = new Rectangle(RT.X, RT.Y + 4, 17, 17); using (Pen p = new Pen(Celeste, 1.5f)) g.DrawRectangle(p, c); if (Tutorial) using (Brush k = new SolidBrush(Verde)) g.FillRectangle(k, c.X + 4, c.Y + 4, 10, 10); T(g, "Ver el tutorial del juego (en prueba)", 16, false, sobre == "t" ? Color.White : Gris, RT.X + 25, RT.Y + 3); }
    T(g, "PC detectada", 13, true, Celeste, 29, 480); T(g, equipo, 14, false, Gris, 29, 498);
    bool v = Valido; Caja(g, RE, v ? (sobre == "e" ? Color.FromArgb(255, 164, 60) : Naranja) : Color.FromArgb(52, 60, 68), v ? Color.FromArgb(206, 84, 0) : Color.FromArgb(36, 42, 48), v ? Color.FromArgb(255, 190, 110) : Color.FromArgb(70, 80, 90), 1); Centro(g, "EMPEZAR", 20, v ? Color.White : Gris, RE);
    Caja(g, RS, sobre == "s" ? Color.FromArgb(66, 80, 92) : Color.FromArgb(40, 50, 60), Color.FromArgb(22, 29, 36), Color.FromArgb(78, 94, 108), 1); Centro(g, "SALIR", 20, Color.White, RS);
  }
} }
