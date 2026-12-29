using System; using System.Collections.Generic; using System.Diagnostics; using System.Drawing; using System.Drawing.Drawing2D; using System.IO; using System.IO.Compression; using System.Text; using System.Security.Cryptography; using System.Reflection; using System.Text.RegularExpressions; using System.Threading; using System.Windows.Forms;
[assembly: AssemblyTitle("Instalador de Call of Duty Online")] [assembly: AssemblyVersion("1.1.0.0")]
class Banda : Control {
  readonly Image logo; public Banda(Image l) { logo = l; DoubleBuffered = true; }
  protected override void OnPaint(PaintEventArgs e) {
    Graphics g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias; g.InterpolationMode = InterpolationMode.HighQualityBicubic;
    using (LinearGradientBrush b = new LinearGradientBrush(ClientRectangle, Color.FromArgb(58, 64, 74), Color.FromArgb(14, 17, 23), 90f)) g.FillRectangle(b, ClientRectangle);
    float cx = Width * 0.5f, cy = Height * 0.44f;
    for (int i = 0; i < 9; i++) { float r = 34 + i * 27; using (Pen p = new Pen(Color.FromArgb(Math.Max(8, 46 - i * 4), 170, 196, 222), i % 2 == 0 ? 7 : 2)) g.DrawArc(p, cx - r, cy - r, r * 2, r * 2, 200 + i * 23, 250); }
    using (GraphicsPath q = new GraphicsPath()) { q.AddEllipse(cx - 110, cy - 80, 220, 160); using (PathGradientBrush b = new PathGradientBrush(q)) { b.CenterColor = Color.FromArgb(150, 0, 110, 230); b.SurroundColors = new[] { Color.FromArgb(0, 0, 60, 160) }; g.FillPath(b, q); } }
    if (logo != null) { float w = Width - 26, h = logo.Height * w / logo.Width; g.DrawImage(logo, 13, cy - h / 2, w, h); }
    using (Pen p = new Pen(Color.FromArgb(120, 130, 142))) g.DrawLine(p, Width - 1, 0, Width - 1, Height);
  }
}
class Item { public string Raiz, Ruta; public long Tam, Fecha; public bool Dir; }
class Cabeza { public byte[] Id; public int Partes; public long Total; public bool Juego; public string Cliente; public List<Item> Items = new List<Item>(); }
// Archivos codol-1.bin, codol-2.bin...: bloques con tipo, tamanos y huella SHA-256.
static class Paquete {
  public const long Parte = 2000000000L; const int B = 4 << 20; static readonly byte[] Magia = Encoding.ASCII.GetBytes("CODOLBIN"); const int LugarPartes = 28;
  public static string Nombre(string d, int n) { return Path.Combine(d, "codol-" + n + ".bin"); }
  static int Llenar(Stream s, byte[] b, int n) { int t = 0, k; while (t < n && (k = s.Read(b, t, n - t)) > 0) t += k; return t; }
  static byte[] Exacto(Stream s, int n) { byte[] b = new byte[n]; if (n < 0 || Llenar(s, b, n) != n) throw new Exception("Un archivo .bin est\u00E1 incompleto."); return b; }
  static FileStream Abrir(string d, int n, byte[] id) {
    if (!File.Exists(Nombre(d, n))) throw new Exception("Falta el archivo codol-" + n + ".bin. Todos deben estar junto al instalador.");
    FileStream f = new FileStream(Nombre(d, n), FileMode.Open, FileAccess.Read, FileShare.Read, 1 << 16, FileOptions.SequentialScan); byte[] h = Exacto(f, 32);
    for (int i = 0; i < 8; i++) if (h[i] != Magia[i]) { f.Dispose(); throw new Exception("codol-" + n + ".bin no es v\u00E1lido."); }
    if (BitConverter.ToInt32(h, 24) != n) { f.Dispose(); throw new Exception("codol-" + n + ".bin tiene otro n\u00FAmero."); }
    if (id != null) for (int i = 0; i < 16; i++) if (h[8 + i] != id[i]) { f.Dispose(); throw new Exception("codol-" + n + ".bin es de otro paquete."); }
    return f;
  }
  static FileStream Nueva(string d, int n, byte[] id) { FileStream f = new FileStream(Nombre(d, n), FileMode.CreateNew, FileAccess.ReadWrite); f.Write(Magia, 0, 8); f.Write(id, 0, 16); f.Write(BitConverter.GetBytes(n), 0, 4); f.Write(new byte[4], 0, 4); return f; }
  static byte[] Apretar(byte[] b, int n) { using (MemoryStream m = new MemoryStream(n)) { using (DeflateStream z = new DeflateStream(m, CompressionMode.Compress, true)) z.Write(b, 0, n); return m.ToArray(); } }
  static byte[] Soltar(byte[] c, int n) { using (DeflateStream z = new DeflateStream(new MemoryStream(c), CompressionMode.Decompress)) return Exacto(z, n); }
  static void Bloque(Stream f, SHA256 h, byte[] b, int n, bool probar) {
    byte[] c = probar ? Apretar(b, n) : null; bool z = c != null && c.Length < n * 0.97; f.WriteByte((byte)(z ? 1 : 0)); f.Write(BitConverter.GetBytes(n), 0, 4); f.Write(BitConverter.GetBytes(z ? c.Length : n), 0, 4); f.Write(h.ComputeHash(b, 0, n), 0, 32); if (z) f.Write(c, 0, c.Length); else f.Write(b, 0, n);
  }
  static byte[] Leer(Stream f, SHA256 h) {
    byte[] q = Exacto(f, 41); int n = BitConverter.ToInt32(q, 1), c = BitConverter.ToInt32(q, 5); if (n < 0 || n > 1 << 28 || c < 0 || c > 1 << 28) throw new Exception("Un archivo .bin est\u00E1 da\u00F1ado.");
    byte[] d = Exacto(f, c); try { if (q[0] == 1) d = Soltar(d, n); } catch { throw new Exception("Un archivo .bin est\u00E1 da\u00F1ado."); } byte[] k = h.ComputeHash(d); for (int i = 0; i < 32; i++) if (k[i] != q[9 + i]) throw new Exception("Un archivo .bin est\u00E1 da\u00F1ado."); return d;
  }
  public static Cabeza Ver(string d) { using (FileStream f = Abrir(d, 1, null)) return Ver(f); }
  static Cabeza Ver(FileStream f) {
    long p = f.Position; f.Position = 0; byte[] h = Exacto(f, 32); f.Position = p; Cabeza c = new Cabeza(); c.Id = new byte[16]; Array.Copy(h, 8, c.Id, 0, 16); c.Partes = BitConverter.ToInt32(h, LugarPartes); if (c.Partes < 1) throw new Exception("El reempaquetado no se termin\u00F3 de crear.");
    using (SHA256 s = SHA256.Create()) using (BinaryReader r = new BinaryReader(new MemoryStream(Leer(f, s)), Encoding.UTF8)) { c.Juego = r.ReadBoolean(); c.Cliente = r.ReadString(); c.Total = r.ReadInt64(); int n = r.ReadInt32(); for (int i = 0; i < n; i++) { Item x = new Item(); x.Raiz = ""; x.Ruta = r.ReadString(); x.Dir = r.ReadBoolean(); x.Tam = r.ReadInt64(); x.Fecha = r.ReadInt64(); c.Items.Add(x); } } return c;
  }
  static bool YaApretado(string p) { p = p.ToLower(); return p.EndsWith(".ifs") || p.EndsWith(".bk2") || p.EndsWith(".mp4") || p.EndsWith(".cab") || p.EndsWith(".zip"); }
  public static void Crear(string d, Cabeza c, Action<long, string> av) {
    c.Id = Guid.NewGuid().ToByteArray(); MemoryStream m = new MemoryStream(); BinaryWriter w = new BinaryWriter(m, Encoding.UTF8); w.Write(c.Juego); w.Write(c.Cliente); w.Write(c.Total); w.Write(c.Items.Count); foreach (Item x in c.Items) { w.Write(x.Ruta); w.Write(x.Dir); w.Write(x.Tam); w.Write(x.Fecha); } w.Flush();
    int n = 1; FileStream f = Nueva(d, 1, c.Id); byte[] b = new byte[B];
    try { using (SHA256 h = SHA256.Create()) { byte[] ix = m.ToArray(); Bloque(f, h, ix, ix.Length, true);
      foreach (Item x in c.Items) { if (x.Dir) continue; long falta = x.Tam; bool pr = !YaApretado(x.Ruta);
        using (FileStream e = new FileStream(x.Raiz, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete, 1 << 16, FileOptions.SequentialScan)) { while (falta > 0) { int q = (int)Math.Min(B, falta); if (Llenar(e, b, q) != q) throw new Exception("Este archivo cambi\u00F3 mientras se copiaba: " + x.Ruta); if (f.Length + q + 41 > Parte) { f.Dispose(); n++; f = Nueva(d, n, c.Id); } Bloque(f, h, b, q, pr); falta -= q; av(q, x.Ruta); } if (e.ReadByte() >= 0) throw new Exception("Este archivo cambi\u00F3 mientras se copiaba: " + x.Ruta); } }
      } f.Dispose(); } finally { f.Dispose(); }
    using (FileStream g = new FileStream(Nombre(d, 1), FileMode.Open, FileAccess.Write)) { g.Position = LugarPartes; g.Write(BitConverter.GetBytes(n), 0, 4); } c.Partes = n;
  }
  // a == null: solo comprueba que todo se pueda leer.
  public static Cabeza Sacar(string d, string a, Action<long, string> av) {
    FileStream f = Abrir(d, 1, null); int n = 1; string raiz = a == null ? null : Path.GetFullPath(a).TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar;
    try { using (SHA256 h = SHA256.Create()) { Cabeza c = Ver(f); for (int i = 2; i <= c.Partes; i++) Abrir(d, i, c.Id).Dispose();
      foreach (Item x in c.Items) { string p = null; if (a != null) { p = Path.GetFullPath(Path.Combine(raiz, x.Ruta.Replace('\\', Path.DirectorySeparatorChar))); if (!p.StartsWith(raiz, StringComparison.OrdinalIgnoreCase)) throw new Exception("Un archivo .bin tiene una ruta no v\u00E1lida."); }
        if (x.Dir) { if (p != null) Directory.CreateDirectory(p); continue; } long falta = x.Tam;
        using (Stream o = p == null ? Stream.Null : new FileStream(p, FileMode.CreateNew, FileAccess.Write)) while (falta > 0) { if (f.Position == f.Length) { f.Dispose(); n++; f = Abrir(d, n, c.Id); } byte[] k = Leer(f, h); if (k.Length == 0 || k.Length > falta) throw new Exception("Un archivo .bin est\u00E1 da\u00F1ado."); o.Write(k, 0, k.Length); falta -= k.Length; av(k.Length, x.Ruta); }
        if (p != null) File.SetLastWriteTimeUtc(p, new DateTime(x.Fecha, DateTimeKind.Utc)); } return c; } } finally { f.Dispose(); }
  }
}
public class Asistente : Form {
  public static string Base = "", Reg = "";
  readonly bool crear, bin; Cabeza cab;
  readonly bool quitar; readonly string origen; int paso = 0; Thread hilo; volatile bool cancelar, trabajando; bool ok; string error = "";
  readonly Panel hoja = new Panel(); readonly Button atras = new Button(), sig = new Button(), cerrar = new Button(); readonly Label titulo = new Label(), texto = new Label();
  readonly TextBox carpeta = new TextBox(); readonly Button examinar = new Button(); readonly RadioButton usar = new RadioButton(), copiar = new RadioButton(); readonly Label espacio = new Label(), archivo = new Label(), porc = new Label(); readonly ProgressBar barra = new ProgressBar(); readonly CheckBox abrir = new CheckBox();
  string cliente = "", addons = ""; long tamSrv = -1, tamJuego = -1;
  static readonly string[] SinSrv = { @"managed\logs", @"managed\downloads", @"managed\runtime\offline-runs", @"managed\runtime\game-runs", @"managed\data\launcher-logs", @"managed\data\performance", @"managed\data\offline-saves", @"managed\data\offline-client-settings", @"managed\recovery", @"managed\recovery-receipts", @"managed\recovery-processes", @"managed\recovery-requests", @"managed\recovery-starts", @"managed\runtime\original-installations", @"HISTORIA_PRUEBA\AVANCE_GUARDADO_1" };
  static readonly string[] SinArch = { @"managed\data\launcher.local.json.session.json", @"managed\data\launcher.local.json.last-exit.json", @"managed\data\launcher.local.pre-library-v1.json", @"HISTORIA_PRUEBA\instalado.txt", @"HISTORIA_PRUEBA\registro.txt", @"HISTORIA_PRUEBA\ventana_ember.txt", @"HISTORIA_PRUEBA\partida\perfil_listo.txt", @"HISTORIA_PRUEBA\partida\library_antes.json" };
  static readonly string[] SinAdd = { @"main\demo", @"main\screenshots", "Logs", "archive", "backups", "image_dump", "logs", "tools", "setup" };
  public Asistente(string modo, string o) {
    quitar = modo == "quitar"; crear = modo == "crear"; bin = modo == "bin"; origen = o; Font = new Font("Tahoma", 8.25f); AutoScaleMode = AutoScaleMode.None; Text = quitar ? "Call of Duty Online - Desinstalador" : crear ? "Call of Duty Online - Crear reempaquetado" : "Call of Duty Online - Asistente de instalaci\u00F3n"; ClientSize = new Size(560, 400); FormBorderStyle = FormBorderStyle.FixedDialog; MaximizeBox = false; StartPosition = FormStartPosition.CenterScreen; BackColor = SystemColors.Control;
    try { Icon = new Icon(Path.Combine(Base, "codol.ico")); } catch { }
    Image logo = null; try { logo = Image.FromStream(new MemoryStream(File.ReadAllBytes(Path.Combine(Base, "logo.png")))); } catch { }
    Banda b = new Banda(logo); b.SetBounds(0, 0, 176, 346); Controls.Add(b); hoja.SetBounds(176, 0, 384, 346); hoja.BackColor = Color.White; Controls.Add(hoja);
    Label raya = new Label(); raya.BorderStyle = BorderStyle.Fixed3D; raya.SetBounds(0, 346, 560, 2); Controls.Add(raya);
    titulo.SetBounds(20, 18, 344, 44); titulo.Font = new Font("Tahoma", 11f, FontStyle.Bold); texto.SetBounds(20, 66, 344, 110); hoja.Controls.Add(titulo); hoja.Controls.Add(texto);
    carpeta.SetBounds(20, 112, 262, 22); examinar.SetBounds(288, 111, 76, 23); examinar.Text = "Examinar..."; usar.SetBounds(20, 170, 344, 34); copiar.SetBounds(20, 208, 344, 34); espacio.SetBounds(20, 254, 344, 76); carpeta.Text = @"C:\Juegos\CODOL"; usar.Checked = true;
    barra.SetBounds(20, 150, 344, 20); archivo.SetBounds(20, 128, 344, 16); archivo.AutoEllipsis = true; porc.SetBounds(20, 176, 344, 34); abrir.SetBounds(20, 160, 344, 22); abrir.Text = "Abrir Call of Duty Online ahora"; abrir.Checked = true;
    foreach (Control c in new Control[] { carpeta, examinar, usar, copiar, espacio, barra, archivo, porc, abrir }) { c.Visible = false; hoja.Controls.Add(c); }
    atras.SetBounds(306, 361, 78, 25); sig.SetBounds(384, 361, 78, 25); cerrar.SetBounds(472, 361, 78, 25); cerrar.Text = "Cancelar"; atras.Text = "< Atr\u00E1s"; Controls.Add(atras); Controls.Add(sig); Controls.Add(cerrar); AcceptButton = sig;
    atras.Click += delegate { paso--; Ver(); }; sig.Click += delegate { Siguiente(); }; cerrar.Click += delegate { Close(); };
    examinar.Click += delegate { using (FolderBrowserDialog d = new FolderBrowserDialog()) { d.Description = "Elige d\u00F3nde instalar. Se crear\u00E1 una carpeta para CODOL."; if (d.ShowDialog(this) == DialogResult.OK) carpeta.Text = d.SelectedPath.TrimEnd('\\').EndsWith(Hoja(), StringComparison.OrdinalIgnoreCase) ? d.SelectedPath : Path.Combine(d.SelectedPath, Hoja()); } };
    carpeta.TextChanged += delegate { Espacio(); }; usar.CheckedChanged += delegate { Espacio(); };
    FormClosing += delegate(object x, FormClosingEventArgs e) { if (trabajando) { e.Cancel = true; if (MessageBox.Show(this, "\u00BFQuieres cancelar?", Text, MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes) cancelar = true; } };
    Shown += delegate { if (crear) Disco(); if (!quitar && !bin) { Thread t = new Thread(Medir); t.IsBackground = true; t.Start(); } };
    if (bin) { try { cab = Paquete.Ver(origen); cliente = cab.Cliente; tamSrv = cab.Total; tamJuego = 0; if (!cab.Juego && Environment.GetEnvironmentVariable("CODOL_CLIENTE") != null) cliente = Environment.GetEnvironmentVariable("CODOL_CLIENTE"); } catch (Exception e) { error = e.Message; } }
    else if (!quitar) Buscar(); if (crear) { copiar.Checked = true; carpeta.Text = @"C:\CODOL_Reempaquetado"; } Ver();
  }
  string Hoja() { return crear ? "CODOL_Reempaquetado" : "CODOL"; }
  void Disco() { // al crear: propone el disco con mas espacio libre
    if (!crear || Path.DirectorySeparatorChar != '\\') return; string m = null; long l = -1;
    foreach (DriveInfo i in DriveInfo.GetDrives()) try { if (i.IsReady && (i.DriveType == DriveType.Fixed || i.DriveType == DriveType.Removable) && i.AvailableFreeSpace > l) { l = i.AvailableFreeSpace; m = i.Name; } } catch { }
    if (m != null) carpeta.Text = m + Hoja();
  }
  static string N(string p) { return Path.DirectorySeparatorChar == '\\' ? p : p.Replace('\\', '/'); }
  static string Unir(string a, string b) { return Path.Combine(a, N(b)); }
  void Buscar() {
    try { Match m = Regex.Match(File.ReadAllText(Unir(origen, @"managed\data\launcher.local.json")), "\"client_root\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\""); cliente = m.Groups[1].Value.Replace("\\\\", "\\"); if (Environment.GetEnvironmentVariable("CODOL_CLIENTE") != null) cliente = Environment.GetEnvironmentVariable("CODOL_CLIENTE"); addons = Path.Combine(Path.GetDirectoryName(cliente), "Addons"); } catch { }
  }
  string fallo = "";
  public static void Nota(string t) { try { File.AppendAllText(Reg, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "  " + t + "\r\n"); } catch { } }
  void Ajustar() { // si el juego completo no cabe en ningun disco, propone el paquete liviano
    foreach (string n in Environment.GetLogicalDrives()) try { DriveInfo i = new DriveInfo(n); if (i.IsReady) Nota("Disco " + n + " " + i.DriveType + " libre " + GB(i.AvailableFreeSpace)); } catch { }
    Nota("Servidor " + GB(tamSrv) + ", juego " + GB(tamJuego)); long l = Libre();
    if (crear && paso < 2 && l >= 0 && l < tamSrv + tamJuego + 536870912L) { usar.Checked = true; Nota("El completo no cabe: se propone el liviano."); }
  }
  void Medir() { try { long a = Pesar(origen, true), b = Pesar(cliente, false) + Pesar(addons, false); BeginInvoke((MethodInvoker)delegate { tamSrv = a; tamJuego = b; Ajustar(); Espacio(); }); } catch (Exception e) { fallo = e.Message; Nota("Medir: " + e); } }
  static string GB(long n) { return n < 0 ? "..." : (n / 1073741824.0).ToString("0.0") + " GB"; }
  long Libre() { try { return new DriveInfo(Path.GetPathRoot(Path.GetFullPath(carpeta.Text))).AvailableFreeSpace; } catch { return -1; } }
  long Hace() { return tamSrv < 0 ? -1 : tamSrv + (copiar.Checked ? tamJuego : 0); }
  void Espacio() { usar.Text = crear ? "Liviano: solo el servidor (el juego se queda donde est\u00E1)" : "Usar el juego donde est\u00E1 ahora (recomendado). No borres esa carpeta."; copiar.Text = crear ? "Completo: el servidor y todo el juego (+" + GB(tamJuego) + ")" : "Copiar tambi\u00E9n el juego a la carpeta nueva (+" + GB(tamJuego) + ")"; long l = Libre(); espacio.Text = "Espacio necesario:  " + GB(Hace()) + "\r\nEspacio disponible:  " + GB(l) + (Hace() > 0 && l >= 0 && l < Hace() + 536870912L ? "\r\n\r\nNo hay espacio en este disco. " + (crear ? "Elige la opci\u00F3n Liviano, o conecta otro disco." : "Elige otro disco.") : ""); espacio.ForeColor = Hace() > 0 && l >= 0 && l < Hace() + 536870912L ? Color.Firebrick : SystemColors.ControlText; }
  void Ver() {
    if (!quitar) Nota("Pantalla " + paso + (crear ? " crear" : bin ? " bin" : " copia") + "  " + carpeta.Text + (copiar.Checked ? "  completo" : "  juego donde esta"));
    foreach (Control c in new Control[] { carpeta, examinar, usar, copiar, espacio, barra, archivo, porc, abrir }) c.Visible = false;
    atras.Enabled = paso == 1 || paso == 2; sig.Enabled = paso != 3; sig.Text = "Siguiente >"; cerrar.Enabled = paso != 4; texto.Height = 110;
    if (quitar) {
      if (paso == 0) { titulo.Text = "Desinstalar Call of Duty Online"; texto.Text = "Se quitar\u00E1 esta instalaci\u00F3n con su servidor y los perfiles que creaste en ella:\r\n\r\n" + origen + "\r\n\r\nTus carpetas originales de Descargas no se tocan."; sig.Text = "Desinstalar"; atras.Enabled = false; }
      else if (paso == 3) { titulo.Text = "Desinstalando"; texto.Text = "Espera un momento..."; Barra(); }
      else { titulo.Text = ok ? "Desinstalaci\u00F3n completa" : "No se pudo desinstalar"; texto.Text = ok ? "Call of Duty Online se quit\u00F3 de esta PC." : error; sig.Text = "Finalizar"; atras.Enabled = false; }
      return;
    }
    if (crear && paso != 1) {
      if (paso == 0) { titulo.Text = "Crear el reempaquetado de Call of Duty Online"; texto.Height = 220; texto.Text = "Esto junta el juego, el servidor, la misi\u00F3n y el video en archivos .bin, con su propio instalador.\r\n\r\nTus archivos originales no se cambian.\r\n\r\nEl juego ya viene comprimido, as\u00ED que casi no baja de peso. Puede tardar bastante.\r\n\r\nCierra el juego y Ember antes de continuar."; }
      else if (paso == 2) { titulo.Text = "Todo listo para crear"; texto.Height = 220; texto.Text = "Carpeta:\r\n    " + carpeta.Text + "\r\n\r\nTipo:\r\n    " + (copiar.Checked ? "Completo, con el juego" : "Liviano, solo el servidor") + "\r\n\r\nPeso aproximado:\r\n    " + GB(Hace()) + "\r\n\r\nHaz clic en Crear para empezar."; sig.Text = "Crear"; }
      else if (paso == 3) { titulo.Text = "Creando los archivos .bin"; texto.Height = 40; texto.Text = "Primero se crean y despu\u00E9s se comprueban uno por uno."; Barra(); }
      else { titulo.Text = ok ? "Reempaquetado listo" : "No se pudo crear"; texto.Height = 90; texto.Text = ok ? "Se crearon " + cab.Partes + " archivos .bin y se comprobaron.\r\n\r\nPara instalar, abre Instalar CODOL en esa carpeta. No separes los archivos." : error; abrir.Text = "Abrir la carpeta ahora"; abrir.Visible = ok; sig.Text = "Finalizar"; }
      return;
    }
    switch (paso) {
      case 0: titulo.Text = "Bienvenido al asistente de instalaci\u00F3n de Call of Duty Online"; texto.Height = 200; texto.Text = "Este asistente instalar\u00E1 el juego con su servidor en tu PC.\r\n\r\nAl terminar tendr\u00E1s un icono CODOL en el escritorio. Con un doble clic se abre el juego directo; el servidor trabaja solo, sin mostrarse.\r\n\r\nCierra el juego antes de continuar.\r\n\r\nHaz clic en Siguiente para continuar."; break;
      case 1: titulo.Text = "Carpeta de instalaci\u00F3n"; texto.Height = 40; texto.Text = "Elige d\u00F3nde se instalar\u00E1. El juego necesita una carpeta con letras y n\u00FAmeros simples."; carpeta.Visible = examinar.Visible = espacio.Visible = true; usar.Visible = copiar.Visible = !bin; if (crear) { titulo.Text = "D\u00F3nde guardarlo"; texto.Text = "Elige un disco con espacio. Puede ser un disco externo o una memoria USB."; } Espacio(); break;
      case 2: titulo.Text = "Todo listo para instalar"; texto.Height = 220; texto.Text = "Carpeta:\r\n    " + carpeta.Text + "\r\n\r\nJuego:\r\n    " + (copiar.Checked || bin && cab.Juego ? "Se instala en la carpeta nueva" : "Se usa desde " + cliente) + "\r\n\r\nIncluye:\r\n    Servidor oculto, misi\u00F3n Zona del accidente, video de inicio y pantalla de perfil.\r\n\r\nHaz clic en Instalar para empezar."; sig.Text = "Instalar"; break;
      case 3: titulo.Text = "Instalando"; texto.Height = 40; texto.Text = "Espera mientras se copian los archivos. Puede tardar varios minutos."; Barra(); break;
      default: titulo.Text = ok ? "Instalaci\u00F3n completa" : "La instalaci\u00F3n no termin\u00F3"; texto.Height = 90; texto.Text = ok ? "Call of Duty Online se instal\u00F3 correctamente.\r\n\r\nAbre el icono CODOL de tu escritorio cuando quieras jugar." : error; abrir.Visible = ok; sig.Text = "Finalizar"; break;
    }
  }
  void Barra() { barra.Value = 0; barra.Visible = archivo.Visible = porc.Visible = true; archivo.Text = porc.Text = ""; atras.Enabled = false; }
  bool Mal(string m) { Nota("Aviso: " + m.Replace("\r\n", " ")); MessageBox.Show(this, m, Text, MessageBoxButtons.OK, MessageBoxIcon.Warning); return true; }
  static bool Abierto() { foreach (string n in new[] { "codol-launcher", "codol-launcher-backend", "codol-platform", "codol_dedrun", "codol1649370-compatible" }) if (Process.GetProcessesByName(n).Length > 0) return true; return false; }
  void Siguiente() {
    if (paso == 4) { if (ok && !quitar && abrir.Checked) try { if (crear) Process.Start("explorer.exe", "\"" + carpeta.Text + "\""); else Process.Start(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "CODOL.lnk")); } catch { } Close(); return; }
    if (bin && cab == null) { Mal(error); return; }
    if (Abierto()) { Mal("Cierra el juego y Ember, espera unos 10 segundos y vuelve a intentar."); return; }
    if (quitar) { paso = 3; Ver(); Empezar(Quitar); return; }
    if (bin && paso == 0 && !cab.Juego && !File.Exists(Path.Combine(cliente, "codol1649370-compatible.exe"))) { Mal("Este paquete es liviano y necesita el juego en:\r\n" + cliente); return; }
    if (!bin && paso == 0 && (!File.Exists(Unir(origen, @"managed\program\codol-launcher.exe")) || !File.Exists(Path.Combine(cliente, "codol1649370-compatible.exe")))) { Mal("No encuentro Ember o el juego. Este instalador tiene que estar dentro de EmberForge_PRUEBA, o junto a sus archivos .bin."); return; }
    if (paso == 1) {
      string d; try { d = Path.GetFullPath(carpeta.Text.Trim()).TrimEnd('\\'); } catch { Mal("Esa carpeta no es v\u00E1lida."); return; }
      if (d.Length < 5 || d.Length > 60 || !Regex.IsMatch(d, Path.DirectorySeparatorChar == '\\' ? @"^[A-Za-z]:\\[A-Za-z0-9 _.\-\\]+$" : "^/")) { Mal("Usa una ruta corta, con letras y n\u00FAmeros sin tildes. Por ejemplo: C:\\Juegos\\CODOL"); return; }
      if (!(bin && cab.Juego) && (d + "\\").StartsWith(Path.GetDirectoryName(cliente) + "\\", StringComparison.OrdinalIgnoreCase) || (d + "\\").StartsWith(origen.TrimEnd('\\') + "\\", StringComparison.OrdinalIgnoreCase)) { Mal("Elige una carpeta aparte, fuera de Ember, del juego y del instalador."); return; }
      if (Directory.Exists(d) && Directory.GetFileSystemEntries(d).Length > 0) { Mal("Esa carpeta ya tiene archivos. Elige otra, o desinstala primero la versi\u00F3n anterior."); return; }
      if (tamSrv < 0) { Mal(fallo != "" ? "No pude leer los archivos:\r\n" + fallo : "Todav\u00EDa estoy calculando el tama\u00F1o. Espera unos segundos."); return; }
      if (Libre() < Hace() + 536870912L) { Mal(crear ? "No hay espacio en ese disco. Conecta otro disco o elige la opci\u00F3n liviana." : "No hay espacio suficiente. Libera espacio o elige otro disco."); return; }
      carpeta.Text = d;
    }
    paso++; Ver(); if (paso == 3) Empezar(crear ? (ThreadStart)Crear : Instalar);
  }
  void Empezar(ThreadStart f) {
    trabajando = true; cancelar = false; ok = false; error = "";
    hilo = new Thread(delegate() { try { f(); ok = true; } catch (OperationCanceledException) { error = "Se cancel\u00F3 y se quit\u00F3 lo que se hab\u00EDa copiado."; } catch (Exception e) { error = "Ocurri\u00F3 un problema:\r\n" + e.Message; Nota("Paso 3: " + e); } trabajando = false; try { BeginInvoke((MethodInvoker)delegate { paso = 4; Nota(ok ? "Terminado bien." : "No termin\u00F3: " + error); Ver(); }); } catch { } }); hilo.IsBackground = true; hilo.Start();
  }
  bool Fuera(string rel, bool srv, bool dir) {
    rel = rel.Replace('/', '\\');
    if (srv) { if (dir) return !(rel.StartsWith("managed", StringComparison.OrdinalIgnoreCase) || rel.StartsWith("HISTORIA_PRUEBA", StringComparison.OrdinalIgnoreCase)) || Array.Exists(SinSrv, delegate(string x) { return rel.Equals(x, StringComparison.OrdinalIgnoreCase); }); return rel.IndexOf('\\') < 0 && !rel.Equals("codol-installation.json", StringComparison.OrdinalIgnoreCase) || rel.EndsWith(".lock", StringComparison.OrdinalIgnoreCase) && rel.IndexOf("offline", StringComparison.OrdinalIgnoreCase) >= 0 || Array.Exists(SinArch, delegate(string x) { return rel.Equals(x, StringComparison.OrdinalIgnoreCase); }); }
    return dir ? Array.Exists(SinAdd, delegate(string x) { return rel.Equals(x, StringComparison.Ordinal); }) : rel.Equals("image_dump.zip", StringComparison.OrdinalIgnoreCase);
  }
  void Recorrer(string baseD, string rel, bool srv, Action<string, long> f, Action<string> g) {
    string d = rel == "" ? baseD : Path.Combine(baseD, rel); if (g != null) g(rel);
    foreach (FileInfo i in new DirectoryInfo(d).GetFiles()) { string r = rel == "" ? i.Name : Path.Combine(rel, i.Name); if (!Fuera(r, srv, false)) f(r, i.Length); }
    foreach (DirectoryInfo i in new DirectoryInfo(d).GetDirectories()) { string r = rel == "" ? i.Name : Path.Combine(rel, i.Name); if ((i.Attributes & FileAttributes.ReparsePoint) != 0) continue; if (Fuera(r, srv, true)) { if (g != null && srv && r.StartsWith("managed", StringComparison.OrdinalIgnoreCase)) g(r); continue; } Recorrer(baseD, r, srv, f, g); }
  }
  long Pesar(string d, bool srv) { long t = 0; if (Directory.Exists(d)) Recorrer(d, "", srv, delegate(string r, long n) { t += n; }, null); return t; }
  long hecho, total; DateTime pinta = DateTime.MinValue;
  void Pinta(string n, bool ya) { if (!ya && (DateTime.Now - pinta).TotalMilliseconds < 120) return; pinta = DateTime.Now; int p = total > 0 ? (int)Math.Min(100, hecho * 100 / total) : 0; string m = GB(hecho) + " de " + GB(total) + "   (" + p + "%)"; try { BeginInvoke((MethodInvoker)delegate { barra.Value = p; archivo.Text = n; porc.Text = m; }); } catch { } }
  void Copia(string de, string a, bool srv) {
    byte[] buf = new byte[1 << 20];
    Recorrer(de, "", srv, delegate(string r, long n) {
      using (FileStream x = new FileStream(Path.Combine(de, r), FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete, 1 << 16, FileOptions.SequentialScan)) using (FileStream y = new FileStream(Path.Combine(a, r), FileMode.CreateNew, FileAccess.Write)) { int k; while ((k = x.Read(buf, 0, buf.Length)) > 0) { if (cancelar) throw new OperationCanceledException(); y.Write(buf, 0, k); hecho += k; Pinta(r, false); } }
      File.SetLastWriteTimeUtc(Path.Combine(a, r), File.GetLastWriteTimeUtc(Path.Combine(de, r)));
    }, delegate(string r) { Directory.CreateDirectory(r == "" ? a : Path.Combine(a, r)); });
  }
  void Instalar() {
    string d = carpeta.Text; bool conJuego = copiar.Checked; hecho = 0; total = Math.Max(1, Hace()); bool creada = !Directory.Exists(d);
    try {
      Directory.CreateDirectory(d); File.WriteAllText(Path.Combine(d, "codol_instalado.txt"), "Carpeta creada por el instalador de CODOL.");
      string srv = Path.Combine(d, "Servidor"); if (bin) Paquete.Sacar(origen, d, Avanza); else Copia(origen, srv, true);
      foreach (string x in new[] { @"managed\logs\platform", @"managed\recovery\original164" }) Directory.CreateDirectory(Unir(srv, x));
      string cli = cliente; if (bin) { if (cab.Juego) cli = Path.Combine(Path.Combine(d, "Juego"), cab.Cliente); } else if (conJuego) { string j = Path.Combine(d, "Juego"); cli = Path.Combine(j, Path.GetFileName(cliente)); Copia(cliente, cli, false); Copia(addons, Path.Combine(j, "Addons"), false); }
      hecho = total; Pinta("Configurando...", true);
      File.WriteAllText(Path.Combine(d, "Desinstalar CODOL.bat"), Boton("Servidor\\HISTORIA_PRUEBA\\instalador", "quitar")); string lic = Unir(srv, @"managed\program\LICENSE"); if (File.Exists(lic)) File.Copy(lic, Path.Combine(d, "Licencia de Ember.txt"), true);
      Guion(Unir(srv, @"HISTORIA_PRUEBA\instalador\configurar.ps1"), "-Destino \"" + d + "\" -Cliente \"" + cli + "\"");
    } catch { Pinta("Deshaciendo...", true); try { if (creada) Directory.Delete(d, true); else Vaciar(d); } catch { } throw; }
  }
  static string Boton(string c, string m) { return "@echo off\r\ntitle Call of Duty Online\r\ncd /d \"%TEMP%\"\r\npowershell -NoProfile -STA -ExecutionPolicy Bypass -File \"%~dp0" + c + "\\asistente.ps1\" -Modo " + m + " -Origen \"%~dp0.\" & exit\r\n"; }
  void Avanza(long n, string r) { if (cancelar) throw new OperationCanceledException(); hecho += n; Pinta(r, false); }
  void Meter(Cabeza c, string de, string a, bool srv) {
    Recorrer(de, "", srv, delegate(string r, long n) { FileInfo i = new FileInfo(Path.Combine(de, r)); Item x = new Item(); x.Raiz = i.FullName; x.Ruta = (a + "\\" + r).Replace('/', '\\'); x.Tam = i.Length; x.Fecha = i.LastWriteTimeUtc.Ticks; c.Total += x.Tam; c.Items.Add(x); },
      delegate(string r) { Item x = new Item(); x.Ruta = (r == "" ? a : a + "\\" + r).Replace('/', '\\'); x.Dir = true; c.Items.Add(x); });
  }
  void Crear() {
    string d = carpeta.Text; bool creada = !Directory.Exists(d); Cabeza c = new Cabeza(); c.Juego = copiar.Checked; c.Cliente = c.Juego ? Path.GetFileName(cliente) : cliente;
    try {
      Directory.CreateDirectory(d); Meter(c, origen, "Servidor", true); if (c.Juego) { Item j = new Item(); j.Ruta = "Juego"; j.Dir = true; c.Items.Add(j); Meter(c, cliente, "Juego\\" + c.Cliente, false); Meter(c, addons, "Juego\\Addons", false); }
      hecho = 0; total = Math.Max(1, c.Total * 2); Paquete.Crear(d, c, Avanza);
      Paquete.Sacar(d, null, delegate(long n, string r) { Avanza(n, "Comprobando: " + r); }); cab = c;
      string y = Path.Combine(d, "instalador"); Directory.CreateDirectory(y); foreach (string x in new[] { "asistente.ps1", "Instalar.cs", "logo.png", "codol.ico" }) File.Copy(Path.Combine(Base, x), Path.Combine(y, x), true); File.WriteAllText(Path.Combine(d, "Instalar CODOL.bat"), Boton("instalador", "bin")); string lic = Unir(origen, @"managed\program\LICENSE"); if (File.Exists(lic)) File.Copy(lic, Path.Combine(d, "Licencia de Ember.txt"), true); hecho = total; Pinta("", true);
    } catch { try { if (creada) Directory.Delete(d, true); else Vaciar(d); } catch { } throw; }
  }
  static void Guion(string f, string args) {
    ProcessStartInfo i = new ProcessStartInfo(Environment.GetEnvironmentVariable("CODOL_PWSH") ?? "powershell.exe", "-NoProfile -ExecutionPolicy Bypass -File \"" + f + "\" " + args + (Environment.GetEnvironmentVariable("CODOL_PRUEBA") != null ? " -SinAccesos" : "")); i.UseShellExecute = false; i.CreateNoWindow = true; i.RedirectStandardError = true;
    using (Process p = Process.Start(i)) { string e = p.StandardError.ReadToEnd(); p.WaitForExit(); if (p.ExitCode != 0) throw new Exception("No pude configurar Ember. " + (e.Length > 400 ? e.Substring(0, 400) : e)); }
  }
  static void Vaciar(string d) { foreach (string x in Directory.GetDirectories(d)) { new DirectoryInfo(x).Attributes = FileAttributes.Directory; Directory.Delete(x, true); } foreach (string x in Directory.GetFiles(d)) { File.SetAttributes(x, FileAttributes.Normal); File.Delete(x); } }
  void Quitar() {
    if (!File.Exists(Path.Combine(origen, "codol_instalado.txt")) || !Directory.Exists(Path.Combine(origen, "Servidor"))) throw new Exception("Esta carpeta no la cre\u00F3 el instalador, as\u00ED que no la borro.");
    BeginInvoke((MethodInvoker)delegate { barra.Style = ProgressBarStyle.Marquee; });
    foreach (string x in new[] { "Servidor", "Juego" }) { string p = Path.Combine(origen, x); if (Directory.Exists(p)) { new DirectoryInfo(p).Attributes = FileAttributes.Directory; Normal(p); Directory.Delete(p, true); } }
    foreach (string x in new[] { "Licencia de Ember.txt", "Desinstalar CODOL.bat", "codol_instalado.txt" }) { string p = Path.Combine(origen, x); for (int k = 0; k < 20 && File.Exists(p); k++) try { File.Delete(p); } catch { Thread.Sleep(250); } }
    if (Directory.GetFileSystemEntries(origen).Length == 0) try { Directory.Delete(origen); } catch { }
    foreach (Environment.SpecialFolder c in new[] { Environment.SpecialFolder.DesktopDirectory, Environment.SpecialFolder.Programs }) { string p = Path.Combine(Environment.GetFolderPath(c), "CODOL.lnk"); try { if (File.Exists(p)) File.Delete(p); } catch { } }
    try { Microsoft.Win32.Registry.CurrentUser.DeleteSubKeyTree(@"Software\Microsoft\Windows\CurrentVersion\Uninstall\CODOL_Local"); } catch { }
  }
  static void Normal(string d) { foreach (string x in Directory.GetFiles(d, "*", SearchOption.AllDirectories)) if ((File.GetAttributes(x) & FileAttributes.ReadOnly) != 0) File.SetAttributes(x, FileAttributes.Normal); }
  public static void Abrir(string modo, string origen) {
    Application.ThreadException += delegate(object x, ThreadExceptionEventArgs e) { Nota("Error: " + e.Exception); MessageBox.Show(e.Exception.Message, "Call of Duty Online", MessageBoxButtons.OK, MessageBoxIcon.Error); };
    AppDomain.CurrentDomain.UnhandledException += delegate(object x, UnhandledExceptionEventArgs e) { Nota("Error grave: " + e.ExceptionObject); };
    Application.EnableVisualStyles(); Asistente f = new Asistente(modo, origen); f.Shown += delegate { f.TopMost = true; f.Activate(); f.TopMost = false; }; Application.Run(f);
  }
}
