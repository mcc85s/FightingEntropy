// FightingEntropy.Linux
using System;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.Diagnostics;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.NetworkInformation;
using System.Runtime.InteropServices;
using System.Security;
using System.Security.Principal;
using System.Security.Cryptography.X509Certificates;
using System.Text;
using System.Text.RegularExpressions;
using FightingEntropy.Core;
using FightingEntropy.Core.Interop;
using System.Runtime.Serialization;
using System.Data;

namespace FightingEntropy
{
    namespace Linux
    {
        namespace Interop
        {
            public sealed class Controller : Core.Interop.Controller
            {
                public override ILogical                Logical { get; }
                public override IProcess                Process { get; }
                public override ISecurity              Security { get; }
                public override IConfiguration    Configuration { get; }
                public override IFileSystem          FileSystem { get; }
                public override INetwork                Network { get; }
                public override IHardware              Hardware { get; }
                public override ITransfer              Transfer { get; }
                public override IService                Service => throw new NotImplementedException(); // { get; }
                public override ICommand                Command => throw new NotImplementedException(); // { get; }
                public Controller()
                {
                    // Set the bridge
                           Bridge = Forward;

                    // Assign the controllers
                           Logical = new       Logical.Manager(GetConsole, Bridge);
                           Process = new       Process.Manager(GetConsole, Bridge);
                          Security = new      Security.Manager(GetConsole, Bridge);
                     Configuration = new Configuration.Manager(GetConsole, Bridge);
                        FileSystem = new    FileSystem.Manager(GetConsole, Bridge);
                          Hardware = new      Hardware.Manager(GetConsole, Bridge);
                           Network = new       Network.Manager(GetConsole, Bridge);
                          Transfer = new      Transfer.Manager(GetConsole, Bridge);
                }
                public override void LoadDependencies()
                {
                          Logical.LoadDependencies();
                          Process.LoadDependencies();
                         Security.LoadDependencies();
                    Configuration.LoadDependencies();
                       FileSystem.LoadDependencies();
                         Hardware.LoadDependencies();
                          Network.LoadDependencies();
                         Transfer.LoadDependencies();
                }
                public override void Initialize()
                {
                          Logical.Initialize();
                          Process.Initialize();
                         Security.Initialize(null);
                    Configuration.Initialize();
                       FileSystem.Initialize();
                         Hardware.Initialize();
                          Network.Initialize();
                         Transfer.Initialize();
                }
                public override void Initialize(Core.Platform.Security.Credential credential)
                {
                          Logical.Initialize();
                          Process.Initialize();
                         Security.Initialize(credential);
                    Configuration.Initialize();
                       FileSystem.Initialize();
                         Hardware.Initialize();
                          Network.Initialize();
                         Transfer.Initialize();
                }
                protected object Forward(string name)
                {
                    return name switch
                    {
                              "Logical" => Logical,
                              "Process" => Process,
                             "Security" => Security,
                        "Configuration" => Configuration,
                           "FileSystem" => FileSystem,
                             "Hardware" => Hardware,
                              "Network" => Network,
                             "Transfer" => Transfer,
                                      _ => null
                    };
                }
            }
        }

        namespace Script
        {
            public sealed class Provider : Core.Script.Provider
            {
                public Provider() { }
                public Provider(string fullname, bool force) { }
            }
        }

        namespace Transfer
        {
            public sealed class Manager : Core.Interop.Transfer
            {
                private Func<string, object> Bridge;
                public Manager(Func<Core.Console.Controller> console, Func<string, object> bridge) : base(console)
                {
                    Bridge = bridge;
                }
                public Logical.Manager             LogicalManager() =>       (Logical.Manager)Bridge("Logical");
                public Network.Manager             NetworkManager() =>       (Network.Manager)Bridge("Network");
                public FileSystem.Manager       FileSystemManager() =>    (FileSystem.Manager)Bridge("FileSystem");
                public override void Populate(Core.Platform.Transfer.Node.FileSystem harness)
                {
                    var filesystem = FileSystemManager();

                    var fs = (Core.Transfer.Node.FileSystem)harness;

                    fs.Refresh();

                    // [Source]
                    if (fs.Slot == OpSlot("Source"))
                    {
                        if (!fs.Exists)
                            throw new Exception("Exception [!] Invalid source path");

                        var item = filesystem.GetItem(fs.Fullname);

                        if (item is System.IO.FileInfo)
                        {
                            // single file
                        }

                        if (item is System.IO.DirectoryInfo)
                        {
                            // multiple
                        }
                    }

                    // [Target]
                    if (fs.Slot == OpSlot("Target"))
                    {
                        if (!fs.Exists) filesystem.CreateDirectory(fs.Fullname);

                        fs.Refresh();
                    }
                }
                public override void Populate(Core.Platform.Transfer.Node.Remote harness)
                {
                    var network = NetworkManager();

                    var rm = (Core.Transfer.Node.Remote)harness;

                    if (string.IsNullOrWhiteSpace(rm.Hostname))
                        return;

                    rm.Host = network.TestConnection(rm.Hostname);
                    
                    // some resources may need an API key, (and/or) credentials (do that later)
                    // transfer (to/from) file system
                }
                public override void Populate(Core.Platform.Transfer.Node.Memory harness)
                {
                    // Not exactly sure what I'm gonna do here, but it's here for when I figure that out
                }
                public override void Populate()
                {
                    if (Source != null && Target != null)
                    {
                        Populate((Core.Platform.Transfer.Node.Entry)Source);
                        Populate((Core.Platform.Transfer.Node.Entry)Target);
                    }

                    Entry.Clear();

                    // build the entry list
                    if (Mode == OpMode("Nw_Fs"))
                    {
                        var  src = (Core.Transfer.Node.Remote)Source;
                        var  dst = (Core.Transfer.Node.FileSystem)Target;
                        var item = new Core.Transfer.Entry();

                        string t = System.IO.Path.Combine(dst.Fullname, Source.Name);
                        
                        item.Source = new Core.Transfer.Node.Remote(OpRole("Endpoint"), OpSlot("Source"), Source.Resource);
                        item.Target = new Core.Transfer.Node.FileSystem(OpRole("Endpoint"), OpSlot("Target"), t);

                        // item.Source.Host        = Source.Host;
                        item.Source.Resource    = src.Resource;
                        item.Source.Name        = src.Name;
                        item.Source.Fullname    = src.Fullname;
                        item.Source.Exists      = src.Exists;
                        item.Source.IsDirectory = src.IsDirectory;
                        item.Source.Length      = src.Length;

                        ((Core.Transfer.Node.Remote)item.Source).Protocol = src.Protocol;
                        ((Core.Transfer.Node.Remote)item.Source).Port     = src.Port;
                        ((Core.Transfer.Node.Remote)item.Source).Path     = src.Path;
                        ((Core.Transfer.Node.Remote)item.Source).Query    = src.Query;

                        item.Target.Resource    = t;
                        item.Target.Name        = src.Name;
                        item.Target.Fullname    = t;

                        item.Initialize();

                        Entry.Add(item);
                    }
                    
                    if (Mode == OpMode("Fs_Fs"))
                    {
                        // next objective
                    }
                }
                public override void Transmit(Core.Transfer.Entry entry)
                {
                    if (entry == null)
                        return;

                    string label = Mode switch
                    {
                        Core.Platform.Transfer.Operation.Mode.Fs_Fs => "Copying",
                        Core.Platform.Transfer.Operation.Mode.Fs_Nw => "Uploading",
                        Core.Platform.Transfer.Operation.Mode.Nw_Nw => "Relaying",
                        Core.Platform.Transfer.Operation.Mode.Nw_Fs => "Downloading",
                        _                                           => "Processing",
                    };

                    Update(0, $"{label} [~] {entry.Source.Name}");

                    System.IO.Stream      source = null;
                    System.IO.Stream      target = null;
                    HttpResponseMessage response = null;

                    // Source => FileSystem
                    if (entry.Source.Type == OpType("FileSystem"))
                    {
                        var    fs = (Core.Transfer.Node.FileSystem)entry.Source;

                        if (fs.IsDirectory)
                            throw new Exception("Exception [!] Directory streaming not implemented");

                        source    = new System.IO.FileStream(fs.Fullname, System.IO.FileMode.Open, System.IO.FileAccess.Read);

                        fs.Length = (ulong)source.Length;
                        fs.Exists = true;
                    }

                    // Source => Remote
                    if (entry.Source.Type == OpType("Remote"))
                    {
                        var rm = (Core.Transfer.Node.Remote)entry.Source;

                        if (rm.Protocol == OpProtocol("Https") || rm.Protocol == OpProtocol("Http"))
                        {
                            var     client = new System.Net.Http.HttpClient();
                            response       = client.GetAsync(rm.Resource, HttpCompletionOption.ResponseHeadersRead).Result;

                            rm.StatusCode  = (int)response.StatusCode;

                            if (!response.IsSuccessStatusCode)
                            {
                                rm.Exists  = false;

                                throw new Exception($"HTTP [{rm.StatusCode}] {response.ReasonPhrase}");
                            }

                            rm.ContentType = response.Content.Headers.ContentType?.MediaType;
                            rm.Length      = (ulong)(response.Content.Headers.ContentLength ?? 0);
                            rm.Exists      = true;

                            source         = response.Content.ReadAsStreamAsync().Result;
                        }

                        // need to establish all the other supported protocols here
                        // ftp, sftp, tcp, udp, smb and perhaps others or fewer
                    }

                    // Target => FileSystem
                    if (entry.Target.Type == OpType("FileSystem"))
                    {
                        var fs = (Core.Transfer.Node.FileSystem)entry.Target;

                        string parent = System.IO.Path.GetDirectoryName(fs.Fullname);

                        if (!string.IsNullOrEmpty(parent))
                        {
                            if (!System.IO.Directory.Exists(parent))
                            {
                                System.IO.Directory.CreateDirectory(parent);

                                Update(50, $"Created [+] Parent: '{parent}'");
                            }
                        }

                        if (fs.IsDirectory)
                        {
                            if (!System.IO.Directory.Exists(fs.Fullname))
                            {
                                System.IO.Directory.CreateDirectory(fs.Fullname);

                                Update(50, $"Created [+] Directory: '{fs.Fullname}'");
                            }

                            fs.Refresh();

                            return;
                        }

                        // Existing file?
                        if (fs.Exists)
                        {
                            System.Console.Write($"{fs.Name} already exists. Overwrite? [Y/N]: ");

                            string answer = System.Console.ReadLine();

                            if (!string.Equals(answer, "Y", StringComparison.OrdinalIgnoreCase))
                            {
                                Update(0, $"Skipped [+] {fs.Name}");

                                return;
                            }
                        }

                        target = new System.IO.FileStream(fs.Fullname, System.IO.FileMode.Create, System.IO.FileAccess.Write);

                        // tracker
                        entry.MarkStart();

                        entry.Length = entry.Source.Length;
                        entry.Initialize();

                        ulong  copied = 0;
                        uint progress = 0;
                        byte[] buffer = new byte[8192];
                        int     read;

                        // transfer
                        while (source != null && target != null && (read = source.Read(buffer, 0, buffer.Length)) > 0)
                        {
                            entry.Buffer.Clear();

                            for (int i = 0; i < read; i++)
                                entry.Buffer.Add(buffer[i]);

                            target.Write(buffer, 0, read);

                            copied += (ulong)read;

                            Copied  = new Format.ByteSize("Copied", Copied.Bytes + (ulong)read);

                            entry.Copied = new Format.ByteSize("Copied", copied);

                            while (entry.Status.HasValue && progress < entry.Status.Value.Entry.Count && copied >= entry.Status.Value.Entry[(int)progress].Current)
                            {
                                double elapsed = (DateTime.Now - entry.Start.Value.Value).TotalSeconds;
                                double    rate = elapsed > 0 ? copied / elapsed : 0;
                                ulong   remain = copied < entry.Length ? entry.Length - copied : 0;
                                double     eta = rate > 0 ? remain / rate : 0;

                                string    name = entry.Source.Name;
                                var     status = entry.Status.Value.Entry[(int)progress];
                                var      speed = new Format.ByteSize("Rate",(ulong)rate);
                                var       span = TimeSpan.FromSeconds(eta);

                                System.Console.Write($"\r[{name}] {status} [{speed}/s] ETA {span:hh\\:mm\\:ss}");

                                progress ++;
                            }
                        }

                        source?.Dispose();
                        target?.Dispose();
                        response?.Dispose();

                        System.Console.Write($"\r{new string(' ', System.Console.WindowWidth - 1)}\r");

                        entry.Copied   = new Format.ByteSize("Copied", entry.Length);
                        
                        entry.MarkComplete();

                        if (entry.Target is Core.Transfer.Node.FileSystem targetfs)
                            targetfs.Refresh();

                        Update(1, $"Transferred [+] {entry.Source.Name} ({entry.Copied})");
                    }

                    // Target => Remote
                    if (entry.Target.Type == OpType("Remote"))
                    {
                        // null for now
                    }
                }
                public override string ToString() => $"<{base.ToString()}>";
            }
        }

        namespace Logical
        {
            public class Manager : Core.Interop.Logical
            {
                private Func<string, object> Bridge { get; set; }
                public Manager(Func<Core.Console.Controller> console, Func<string, object> bridge) : base(console)
                {
                    Bridge = bridge;
                }
                public Process.Manager             ProcessManager() =>       (Process.Manager)Bridge("Process");
                public Security.Manager           SecurityManager() =>      (Security.Manager)Bridge("Security");
                public Configuration.Manager ConfigurationManager() => (Configuration.Manager)Bridge("Configuration");
                public Network.Manager             NetworkManager() =>       (Network.Manager)Bridge("Network");
                public Hardware.Manager           HardwareManager() =>      (Hardware.Manager)Bridge("Hardware");
                public FileSystem.Manager       FileSystemManager() =>    (FileSystem.Manager)Bridge("FileSystem");
                public override void Initialize()
                {
                    // null right now
                }
                public override void LoadDependencies()
                {
                    // null right now
                }
                public override void Clear()
                {
                    Domain    = null;
                    Hierarchy = null;
                    Firmware  = null;
                    Os        = null;
                    Computer  = null;

                    Node.Clear();
                }
                public override void Refresh()
                {
                    Clear();

                    ResolveHostname();
                    ResolveDomain();
                    ResolveHierarchy();
                    ResolveFirmware();
                    ResolveOs();
                    ResolveComputer();
                    ResolveNode();
                    ResolveScript();
                }
                public override void ResolveHostname()
                {
                    Hostname = ProcessManager().Run("hostname", "-f");
                }
                public override void ResolveDomain()
                {
                    var       security = SecurityManager();

                    security.ResolveDomain();

                    Domain = security.Domain != null ? security.Domain : null;
                }
                public override void ResolveHierarchy()
                {
                    var       security = SecurityManager();
                    var        process = ProcessManager();

                    if (string.IsNullOrEmpty(Hostname))
                        ResolveHostname();

                    string displayname = security.Domain == null ? Hostname : $"{Hostname}.{security.Domain.Name}";
                    
                    Hierarchy = new Core.Logical.Hierarchy(Hostname, displayname);

                    if (security.Domain != null)
                        ((Core.Logical.Hierarchy)Hierarchy).AssignDomain(security.Domain);
                }
                public override void ResolveFirmware()
                {
                    // dmidecode
                    var process = ProcessManager();
                    var dmi     = process.GetDependency("dmidecode");

                    if (!dmi.Exists) return;

                    dmi.Argument = "-t bios";
                    dmi.Admin    = true;

                    string output = process.Start(dmi);

                    if (string.IsNullOrWhiteSpace(output))
                        return;

                    string[] lines = output.Split("\n");
                    bool  charflag = false;
                    string[] slice; 

                    string        ven = "";
                    string        ser = "";
                    string        ver = "";
                    string        rel = "";
                    uint?        bmaj = null;
                    uint?        bmin = null;
                    uint?        smaj = null;
                    uint?        smin = null;
                    bool         uefi = false;
                    List<string> info = new();

                    foreach (string line in lines)
                    {
                        if (!charflag)
                        {
                            if (Regex.IsMatch(line, @"^SMBIOS\s\d+\.\d+\.\d+"))
                            {
                                // Smbios version
                                slice = line.Split(' ')[1].Split('.');
                                bmaj  = Convert.ToUInt32(slice[0]);
                                bmin  = Convert.ToUInt32(slice[1]);
                            }

                            else if (Regex.IsMatch(line, @"^(Platform Firmware|BIOS) Information"))
                                uefi = line.Contains("Firmware");

                            else if (Regex.IsMatch(line, @"^\t+Vendor:.+"))
                                ven = line[(line.IndexOf(':') + 1)..].Trim();

                            else if (Regex.IsMatch(line, @"^\t+Serial.+"))
                                ser = line[(line.IndexOf(':') + 1)..].Trim();

                            else if (Regex.IsMatch(line, @"^\t+Version:.+"))
                                ver = line[(line.IndexOf(':') + 1)..].Trim();

                            else if (Regex.IsMatch(line, @"^\t+Release Date:\s(.+)"))
                                rel = line[(line.IndexOf(':') + 1)..].Trim();

                            else if (Regex.IsMatch(line, @"^\t+Characteristics:"))
                                charflag = true;

                            else if (Regex.IsMatch(line, @"^\t+(Platform Firmware|BIOS) Revision"))
                            {
                                slice = line[(line.IndexOf(':') + 1)..].Split('.');
                                smaj  = Convert.ToUInt32(slice[0]);
                                smin  = Convert.ToUInt32(slice[1]);
                            }
                        }
                        else
                        {
                            charflag = Regex.IsMatch(line, ":") ? false : true;

                            if (charflag) info.Add(line.Trim());
                        }
                    }

                    Firmware         = new Core.Logical.Firmware(uefi, ven, ser, rel, ver, bmaj, bmin, smaj, smin, info);

                    // sets the flags
                    Firmware.Acpi    = Firmware.Info.FirstOrDefault(x => x.Contains("ACPI"))            == "ACPI is supported";
                    Firmware.Uefi    = Firmware.Info.FirstOrDefault(x => x.Contains("UEFI"))            == "UEFI is supported";
                    Firmware.Virtual = Firmware.Info.FirstOrDefault(x => x.Contains("virtual machine")) == "System is a virtual machine";
                }
                public override void ResolveOs()
                {
                    var       fs = FileSystemManager();
                    var  process = ProcessManager();
                    var    uname = process.GetDependency("uname");

                    string[] content;
                    string    output = null;

                    string   cap = "";
                    string   ver = "";
                    string build = "";
                    string   ser = "";

                    content = fs.GetFileLines("/etc/os-release");

                    cap     = Regex.Match(content.FirstOrDefault(x => x.StartsWith("PRETTY_NAME=")), @"(?<=PRETTY_NAME="")[^""]+(?="")").Value;
                    ver     = Regex.Match(content.FirstOrDefault(x => x.StartsWith("VERSION_ID=")),  @"(?<=VERSION_ID="")[^""]+(?="")").Value;

                    uname.Argument = "-r";

                    output = process.Start(uname);

                    build   = output.Trim();
                    ser     = fs.GetFileText("/etc/machine-id").Trim();;

                    Os      = new Core.Logical.Os(cap, ver, build, ser, null, null, null);
                }
                public override void ResolveComputer()
                {
                    var         fs = FileSystemManager();
                    var    process = ProcessManager();
                    var        dmi = process.GetDependency("dmidecode");
                    var      uname = process.GetDependency("uname");

                    string  output;
                    string[] lines;

                    string     ven = "";
                    string     mod = "";
                    string    prod = "";
                    string     ser = "";
                    string    uuid = "";
                    string chassis = "";
                    string   asset = "";
                    ulong      mem = 0;
                    string    arch = "";

                    if (!dmi.Exists) return;
                    
                    dmi.Argument = "-t system";
                    dmi.Admin    = true;

                    output = process.Start(dmi);

                    if (string.IsNullOrWhiteSpace(output))
                        return;

                    lines = output.Split('\n').Where(x => x.StartsWith('\t')).Select(x => x.Trim('\t')).ToArray();

                    // vendor, model, product, serial, uuid
                    foreach (string line in lines)
                    {
                        if (line.Contains("Manufacturer:"))
                            ven = line[(line.IndexOf(':') + 1)..].Trim();

                        else if (line.Contains("Product Name:"))
                            mod = line[(line.IndexOf(':') + 1)..].Trim();

                        else if (line.Contains("Version:"))
                            prod = line[(line.IndexOf(':') + 1)..].Trim();

                        else if (line.Contains("Serial Number:"))
                            ser = line[(line.IndexOf(':') + 1)..].Trim();

                        else if (line.Contains("UUID:"))
                            uuid = line[(line.IndexOf(':') + 1)..].Trim();
                    }

                    dmi.Argument = "-t chassis";
                    dmi.Admin    = true;

                    output = process.Start(dmi);

                    if (!string.IsNullOrWhiteSpace(output))
                    {
                        lines = output.Split('\n').Where(x => x.StartsWith('\t')).Select(x => x.Trim('\t')).ToArray();

                        // chassis, asset
                        foreach (string line in lines)
                        {
                            if (line.Contains("Type:"))
                                chassis = line[(line.IndexOf(':') + 1)..].Trim();

                            else if (line.Contains("Asset Tag:"))
                                asset   = line[(line.IndexOf(':') + 1)..].Trim();
                        }
                    }

                    // architecture
                    uname.Argument = "-m";

                    output = process.Start(uname);

                    if (!string.IsNullOrWhiteSpace(output))
                        arch = output.Trim();

                    // memory
                    lines = fs.GetFileLines("/proc/meminfo");

                    string memstr = lines.FirstOrDefault(x => x.StartsWith("MemTotal:"));

                    if (!string.IsNullOrEmpty(memstr))
                        mem = Convert.ToUInt64(Regex.Match(memstr, @"\d+").Value) * 1024;

                    Computer = new Core.Logical.Computer(ven, mod, prod, ser, mem, arch, uuid, chassis, asset);
                }
                public override void ResolveNode()
                {
                    var network = NetworkManager();
                    
                    Node.Clear();

                    foreach (var iface in network.Interface)
                    {
                        Update(50, $"Loading [~] Interface: {iface.Description}");

                        Node.Add(new Core.Network.Node((uint)Node.Count, iface));
                    }
                }
                public override void ResolveScript()   => Script   = new Linux.Script.Provider("<not set>", false);
                public override string ToString() => $"<{base.ToString()}>";
            }
        }

        namespace Process
        {
            namespace Sudo
            {
                public enum Status
                {
                    Unspecified = 0,
                    Prompted    = 1,
                    Sent        = 2,
                    Rejected    = 3,
                    Expired     = 4,
                    Accepted    = 5,
                }

                public class Session
                {
                    public Status     Status { get; private set; }
                    public bool     Prompted { get; private set; }
                    public bool         Sent { get; private set; }
                    public bool     Accepted { get; private set; }
                    public bool        Valid => Accepted && Expires != null && DateTime.Now < Expires.Value;
                    public int      ExitCode { get; private set; }
                    public DateTime  Current => DateTime.Now;
                    public DateTime?    Last { get; private set; }
                    public DateTime? Expires { get; private set; }
                    public Session()
                    {
                        Reset();
                    }
                    private void SetStatus(Status status, bool prompted, bool sent, bool accepted, int exitcode, DateTime? last, DateTime? expires)
                    {
                        Status   = status;
                        Prompted = prompted;
                        Sent     = sent;
                        Accepted = accepted;
                        ExitCode = exitcode;
                        Last     = last;
                        Expires  = expires;
                    }
                    public void ApplyCode(int code)
                    {
                        if (code == 0) MarkAccepted();
                        else           MarkRejected();
                    }
                    public void MarkAccepted()
                    {
                        var now = DateTime.Now;

                        SetStatus(Status.Accepted, true, true, true, 0, now, now.AddMinutes(5));
                    }
                    public void        MarkRejected() => SetStatus(Status.Rejected, true, true, false, -1, DateTime.Now, null);
                    public void               Reset() => SetStatus(Status.Unspecified, false, false, false, -1, null, null);
                    public void             Refresh() => Last = DateTime.Now;
                    public override string ToString() => $"<{base.ToString()}>";
                }
            }

            public class Manager : Core.Interop.Process
            {
                private Func<string, object> Bridge { get; set; }
                public Sudo.Session            Sudo { get; set; } = new();
                [DllImport("libc", SetLastError = true, CharSet = CharSet.Ansi)]
                private static extern int readlink(string path, StringBuilder buffer, int bufferSize);
                public Manager(Func<Core.Console.Controller> console, Func<string, object> bridge) : base(console)
                {
                    Bridge = bridge;
                }
                public Security.Manager           SecurityManager() =>      (Security.Manager)Bridge("Security");
                public Configuration.Manager ConfigurationManager() => (Configuration.Manager)Bridge("Configuration");
                public FileSystem.Manager       FileSystemManager() =>    (FileSystem.Manager)Bridge("FileSystem");
                public override void Initialize()
                {
                    // null right now
                }
                public override void LoadDependencies()
                {
                    // null right now
                }
                public string ReadLink(string path)
                {
                    const int bufferSize = 4096;
                    var buffer = new StringBuilder(bufferSize);

                    int result = readlink(path, buffer, bufferSize);

                    if (result < 0)
                        return null; // readlink failed

                    return buffer.ToString(0, result);
                }
                public override void Refresh()
                {
                    Clear("Entry");

                    foreach (var dir in System.IO.Directory.GetDirectories("/proc"))
                    {
                        var name = System.IO.Path.GetFileName(dir);
                        if (!int.TryParse(name, out int pid))
                            continue;

                        var entry = ParseEntry(pid);
                        if (entry != null)
                            Entry.Add(entry);
                    }
                }
                public Core.Platform.Process.Entry ParseEntry(int pid)
                {
                    Core.Platform.Process.Entry proc;

                    string   pathcomm = $"/proc/{pid}/comm";
                    string    pathexe = $"/proc/{pid}/exe";
                    string    pathcmd = $"/proc/{pid}/cmdline";
                    string   pathstat = $"/proc/{pid}/stat";
                    string pathstatus = $"/proc/{pid}/status";

                    string       name = null;
                    string       path = null;
                    string    arglist = null;

                    long        utime = 0;
                    long        stime = 0;
                    long        ticks = 100;
                    double        cpu = 0;
                    string[]   status = Array.Empty<string>();

                    ulong[]       mem = null;
                    ulong      vmsize = 0;
                    ulong       vmrss = 0;
                    ulong      vmswap = 0;
                    int           uid = 0;

                    // cmdline, name + path + arguments
                    if (System.IO.File.Exists(pathcmd))
                    {
                        var raw = System.IO.File.ReadAllText(pathcmd);

                        if (!string.IsNullOrWhiteSpace(raw))
                        {
                            var cmdline = raw.Replace('\0', ' ').Trim();
                            var parts   = cmdline.Split(' ', 2);
                            
                            path        = parts.Length > 0 ? parts[0] : null;
                            arglist     = parts.Length > 1 ? parts[1] : null;

                            if (!string.IsNullOrWhiteSpace(path))
                                name = System.IO.Path.GetFileName(path);
                        }
                    }

                    // comm - if name still empty, get name
                    if (string.IsNullOrWhiteSpace(name) && System.IO.File.Exists(pathcomm))
                    {
                        var comm = System.IO.File.ReadAllText(pathcomm).Trim();

                        if (!string.IsNullOrWhiteSpace(comm))
                            name = comm;
                    }

                    // exe
                    if (string.IsNullOrWhiteSpace(path) && System.IO.File.Exists(pathexe))
                    {
                        var exe = ReadLink(pathexe);

                        if (!string.IsNullOrWhiteSpace(exe))
                        {
                            // set path if cmdline failed to
                            if (string.IsNullOrWhiteSpace(path))
                                path = exe;

                            // if name still empty, get name from exe path
                            if (string.IsNullOrWhiteSpace(name))
                                name = System.IO.Path.GetFileName(exe);
                        }
                    }

                    // stat
                    if (System.IO.File.Exists(pathstat))
                    {
                        var stat  = System.IO.File.ReadAllText(pathstat);
                        var fields = stat.Split(' ');

                        if (fields.Length > 14)
                        {
                            utime = long.Parse(fields[13]);
                            stime = long.Parse(fields[14]);
                        }

                        // if name still empty, get name from stat
                        if (string.IsNullOrWhiteSpace(name))
                        {
                            int start = stat.IndexOf('(');
                            int end   = stat.IndexOf(')');

                            if (start >= 0 && end > start)
                            {
                                var statname = stat.Substring(start + 1, end - start - 1);
                                if (!string.IsNullOrWhiteSpace(statname))
                                {
                                    name = statname;
                                }
                            }
                        }
                    }

                    // if name still null, use PID
                    if (string.IsNullOrWhiteSpace(name))
                        name = $"[{pid}]";

                    // status
                    cpu     = (utime + stime) / (double)ticks;

                    if (System.IO.File.Exists(pathstatus))
                        status = System.IO.File.ReadAllLines(pathstatus);

                    mem        = GetMem(status);
                    if (mem != null)
                    {
                        vmsize = mem[0];
                        vmrss  = mem[1];
                        vmswap = mem[2];
                    }

                    uid    = GetUid(status);

                    proc   = new Core.Platform.Process.Entry(pid, name, path ?? string.Empty, arglist, false, uid, vmrss, vmsize, vmswap, 0, TimeSpan.FromSeconds(cpu), IntPtr.Zero);
                        
                    // dependency lookup for guid
                    var dependency = Dependency.FirstOrDefault(x => x.Id == pid);
                    if (dependency != null)
                        proc.Guid  = dependency.Guid;

                    return proc;
                }
                public ulong[] GetMem(string[] status)
                {
                    string text = string.Join("\n", status);

                    var m = Core.Pattern.Expression.ProcMemory.Match(text);

                    if (!m.Success)
                        return new ulong[] { 0, 0, 0 };

                    ulong vmSize = ulong.Parse(m.Groups[1].Value) * 1024;
                    ulong vmRSS  = ulong.Parse(m.Groups[2].Value) * 1024;
                    ulong vmSwap = ulong.Parse(m.Groups[3].Value) * 1024;

                    return new ulong[] { vmSize, vmRSS, vmSwap };
                }
                public int GetUid(string[] status)
                {
                    var line = status.FirstOrDefault(x => x.StartsWith("Uid:"));
                    if (line == null) return 0;

                    var parts = line.Split(':')[1].Trim().Split('\t');
                    return int.Parse(parts[0]);
                }
                private int EnableSudo()
                {
                    var psi = new ProcessStartInfo
                    {
                        FileName               = "sudo",
                        Arguments              = "-S -p '' -v",
                        RedirectStandardInput  = true,
                        RedirectStandardOutput = true,
                        RedirectStandardError  = true,
                        UseShellExecute        = false
                    };

                    using var proc = System.Diagnostics.Process.Start(psi);

                    var security = SecurityManager();
                    if (security?.Credential?.Password == null)
                        return 1;

                    IntPtr ptr = Marshal.SecureStringToGlobalAllocUnicode(security.Credential.Password);
                    try
                    {
                        string pwd = Marshal.PtrToStringUni(ptr);
                        proc.StandardInput.WriteLine(pwd);
                        proc.StandardInput.Flush();
                    }
                    finally
                    {
                        Marshal.ZeroFreeGlobalAllocUnicode(ptr);
                    }

                    proc.WaitForExit();
                    return proc.ExitCode;
                }
                public void VerifySudoCapability()
                {
                    var psi                    = new ProcessStartInfo
                    {
                        FileName               = "sudo",
                        Arguments              = "-n true",
                        RedirectStandardError  = true,
                        RedirectStandardOutput = true,
                        UseShellExecute        = false
                    };

                    using var proc             = System.Diagnostics.Process.Start(psi);
                    proc.WaitForExit();

                    Sudo.ApplyCode(proc.ExitCode);
                }
                public void VerifySudoCredential()
                {
                    var security = SecurityManager();
                    if (security?.Credential?.Password == null)
                    {
                        Update(-1, "Exception [!] Unable to verify credential");
                        return;
                    }

                    var psi                    = new ProcessStartInfo
                    {
                        FileName               = "sudo",
                        Arguments              = "-S -p '' -v",
                        RedirectStandardInput  = true,
                        RedirectStandardOutput = true,
                        RedirectStandardError  = true,
                        UseShellExecute        = false,
                        CreateNoWindow         = true
                    };

                    using var proc             = System.Diagnostics.Process.Start(psi);

                    System.Console.CancelKeyPress += (sender, e) =>
                    {
                        e.Cancel    = true;
                        try { proc.Kill(); } catch {}
                    };

                    var     errTask = proc.StandardError.ReadToEndAsync();

                    IntPtr      ptr = Marshal.SecureStringToGlobalAllocUnicode(security.Credential.Password);
                    try
                    {
                        string  pwd = Marshal.PtrToStringUni(ptr);

                        byte[] utf8 = System.Text.Encoding.UTF8.GetBytes(pwd + "\n");

                        proc.StandardInput.BaseStream.Write(utf8, 0, utf8.Length);
                        proc.StandardInput.BaseStream.Flush();
                        proc.StandardInput.Close();
                    }
                    finally
                    {
                        Marshal.ZeroFreeGlobalAllocUnicode(ptr);
                    }

                    proc.WaitForExit();
                    _ = errTask.Result;

                    Sudo.ApplyCode(proc.ExitCode);
                }
                public override string Start(Core.Platform.Process.Dependency dep)
                {
                    if (dep == null)
                        return null;

                    if (dep.Admin && !Sudo.Valid)
                    {
                        // Debug("[sudo] NeedsReauth() → Reset()");
                        Sudo.Reset();

                        int code = EnableSudo();
                        Sudo.ApplyCode(code);

                        if (!Sudo.Valid)
                        {
                            Update(-1, "Denied [!] Administrative access");
                            return null;
                        }
                    }

                    var psi = new System.Diagnostics.ProcessStartInfo
                    {
                        FileName               = dep.Admin ? "sudo" : dep.Fullname,
                        Arguments              = dep.Admin ? $"{dep.Fullname} {dep.Argument}" : dep.Argument,
                        WorkingDirectory       = dep.WorkingDirectory == null ? Environment.CurrentDirectory : dep.WorkingDirectory,
                        UseShellExecute        = dep.UseShellExecute,
                        RedirectStandardOutput = dep.RedirectStdOut,
                        RedirectStandardError  = dep.Admin ? true : dep.RedirectStdErr,
                        RedirectStandardInput  = dep.Admin ? true : dep.RedirectStdIn,
                        CreateNoWindow         = dep.CreateNoWindow,
                    };

                    var proc = System.Diagnostics.Process.Start(psi);

                    if (proc == null)
                    {
                        dep.MarkFaulted();
                        // Debug("[error] Process.Start returned null");
                        Update(-1, $"Exception [!] Process faulted: '{dep.DisplayName}/{dep.Guid}'");
                        return string.Empty;
                    }

                    dep.MarkStart(proc.Id);
                    // Debug($"[proc] Started PID={proc.Id}");

                    string stdout = dep.RedirectStdOut ? proc.StandardOutput.ReadToEnd() : null;
                    string stderr = dep.RedirectStdErr ?  proc.StandardError.ReadToEnd() : null;

                    proc.WaitForExit();
                    dep.MarkEnd(proc.ExitCode);

                    if (dep.Admin)
                    {
                        Sudo.ApplyCode(proc.ExitCode);
                        // Debug(Sudo.Valid ? "[sudo] Accepted" : "[sudo] Invalid");
                    }

                    Update(10, $"Started [+] Pid: {dep.Id}, Name/Guid: {dep.DisplayName}/{dep.Guid}");

                    return stdout?.TrimEnd() ?? string.Empty;
                }
                public override void Stop(Core.Platform.Process.Dependency dependency)
                {
                    if (dependency == null)
                        return;

                    var entry = GetProcess(dependency.Id);
                    if (entry == null)
                    {
                        Update(-1, $"Exception [!] Process '{dependency.DisplayName}/{dependency.Guid}' is not running");
                        return;
                    }

                    try
                    {
                        var proc = System.Diagnostics.Process.GetProcessById(entry.Id);
                        proc.Kill();
                        proc.WaitForExit();
                        
                        dependency.State  = Core.Platform.Process.State.Stopped;
                        entry.HasExited = true;

                    }
                    catch
                    {
                        dependency.State = Core.Platform.Process.State.Faulted;
                        Update(-1, $"Exception [!] Process '{dependency.DisplayName}/{dependency.Guid}' faulted");
                    }
                }
                public string Run(string name, string arguments, bool sudo = false)
                {
                    string execution           = arguments != null ? $"{name} {arguments}" : name;

                    var psi                    = new ProcessStartInfo
                    {
                        FileName               = sudo ? "sudo" : name,
                        Arguments              = sudo ? $"-S -n -p '' {execution}" : arguments,
                        RedirectStandardInput  = sudo,
                        RedirectStandardError  = true,
                        RedirectStandardOutput = true,
                        UseShellExecute        = false
                    };

                    using var proc = System.Diagnostics.Process.Start(psi);

                    if (sudo)
                    {
                        var security   = SecurityManager();
                        var credential = security.Credential;

                        if (credential == null || credential.Password == null)
                        {
                            Update(-1, "Exception [!] Sudo execution requires credentials");
                            return null;
                        }
                    
                        IntPtr ptr = Marshal.SecureStringToGlobalAllocUnicode(credential.Password);
                        try
                        {
                            string pwd = Marshal.PtrToStringUni(ptr);
                            proc.StandardInput.WriteLine(pwd);
                            proc.StandardInput.Flush();
                        }
                        finally
                        {
                            Marshal.ZeroFreeGlobalAllocUnicode(ptr);
                        }
                    }

                    string output = proc.StandardOutput.ReadToEnd();
                    proc.WaitForExit();

                    return output != null ? output.TrimEnd() : null;
                }
                public string Run(string name, string arguments)
                {
                    var psi                    = new ProcessStartInfo
                    {
                        FileName               = name,
                        Arguments              = arguments != null ? arguments : null,
                        RedirectStandardError  = true,
                        RedirectStandardOutput = true,
                        UseShellExecute        = false
                    };

                    using var proc = System.Diagnostics.Process.Start(psi);
                    string output  = proc.StandardOutput.ReadToEnd();

                    proc.WaitForExit();

                    return output != null ? output.TrimEnd() : null;
                }
            }
        }

        namespace Security
        {
            using Core.Platform.Security;
            using Core.Platform.Security.Certificate;

            public enum Dependency
            {
                openssl,
                sssctl,
                kinit,
                klist,
                ldapsearch,
            }
            
            public class Identifier : Core.Platform.Security.Identifier
            {
                public Identifier() { }
                public Identifier(string name, string sid) : base(name, sid) { }
                public Identifier(string name, int? uid, int? gid, string sid) : base(name, uid, gid, sid) { }
                public override string ToString() => string.IsNullOrEmpty(Sid) == false ? Sid : $"Uid={Uid}, Gid={Gid}";
            }

            public class Role : Core.Platform.Security.Role
            {
                public Role() { }
                public Role(string line)
                {
                    string[] split = line.Split(':');

                    Name    = split[0];
                    Gid     = int.Parse(split[2]);
                    Rid     = null;
                    Sid     = null;
                    
                    Members = split[3].Split(',').Where(x => x.Length > 0).ToList();
                }
            }

            public class Identity : Core.Platform.Security.Identity
            {
                public Identity() { }
                public Identity(Core.Platform.Security.Account account, List<Role> roles, bool isAdmin)
                {
                    AuthenticationType = Core.Platform.Security.AuthenticationType.Local;
                    ImpersonationLevel = Core.Platform.Security.ImpersonationLevel.None;
                    
                    IsAuthenticated    = account != null;
                    IsGuest            = account.Uid == 65534;
                    IsSystem           = account.Uid == 0;
                    IsAdministrator    = account.Uid == 0 || isAdmin;

                    Name               = account.Username;
                    Domain             = account.Domain ?? "";
                    Id                 = account.Uid.ToString();
                    Role               = roles.Cast<Core.Platform.Security.Role>().ToList();
                }
                public override string ToString() => $"{Name} ({Id})";
            }

            public class Claim : Core.Platform.Security.Claim
            {
                public Claim() { }
                public Claim(string type, string value)
                {
                    Type           = type;
                    Value          = value;

                    Issuer         = null;
                    OriginalIssuer = null;
                    ValueType      = null;
                }
            }

            public class Account : Core.Platform.Security.Account
            {
                public Account() { }
                public Account(uint index, string line)
                {
                    Index             = index;

                    string[] split    = line.Split(':');

                    Username          = split[0];
                    DisplayName       = split[4];
                    UserPrincipalName = null;
                    SamAccountName    = null;
                    Domain            = null;
                    Uid               = int.Parse(split[2]);
                    Gid               = int.Parse(split[3]);
                    Sid               = null;
                    Home              = split[5];
                    Shell             = split[6];
                }
                public Account(uint index, string sam, string name, string dn, string domain, string upn, Identifier sid)
                {
                    Index             = index;       
                    Username          = sam;
                    DisplayName       = name;
                    DistinguishedName = dn;
                    UserPrincipalName = upn;
                    SamAccountName    = sam;
                    Domain            = domain;
                    Uid               = null;
                    Gid               = null;
                    Sid               = sid;
                    Home              = null;
                    Shell             = null;
                }
            }

            public class Principal : Core.Platform.Security.Principal
            {
                public Principal() { }
            }

            public class Context : Core.Platform.Security.Context
            {
                public Context() { }
                public Context(Principal principal, List<Certificate.Entry> certificates)
                {
                    Principal   = principal;

                    if (certificates?.Count > 0)
                        Certificate = certificates.Cast<Core.Platform.Security.Certificate.Entry>().ToList();
                }
            }

            public class Credential : Core.Platform.Security.Credential
            {
                public Credential() { }
            }

            namespace Certificate
            {
                public class Entry : Core.Platform.Security.Certificate.Entry
                {
                    public Entry() { }
                    public Entry(uint index, System.IO.FileInfo file, Store store)
                    {
                        Index         = index;
                        Name          = file.Name;
                        StoreName     = store.DisplayName;
                        StoreLocation = store.Location;

                        if (!string.IsNullOrEmpty(file.LinkTarget))
                        {
                            Symlink  = file.FullName;
                            Fullname = System.IO.Path.GetFullPath(System.IO.Path.Combine(file.DirectoryName, file.LinkTarget));
                        }
                        else
                        {
                            Symlink  = null;
                            Fullname = file.FullName;
                        }

                        Exists       = System.IO.File.Exists(Fullname);
                    }
                }

                public class Store : Core.Platform.Security.Certificate.Store
                {
                    public Store() { }
                    public Store(uint index, string displayname, string fullname)
                    {
                        Index       = index;
                        DisplayName = displayname;

                        Name        = System.IO.Path.GetFileName(fullname);
                        Fullname    = fullname;

                        Refresh();
                    }
                    public void SetStoreLocation()
                    {
                        if (Fullname.StartsWith("/etc/ssl"))
                            Location = Core.Platform.Security.Certificate.StoreLocation.System;

                        else if (Fullname.StartsWith("/usr/local/share"))
                            Location = Core.Platform.Security.Certificate.StoreLocation.App;

                        else if (Fullname.Contains(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile)))
                            Location = Core.Platform.Security.Certificate.StoreLocation.User;

                        else
                            Location = Core.Platform.Security.Certificate.StoreLocation.Unspecified;
                    }
                    public void Check()
                    {
                        Exists = System.IO.Directory.Exists(Fullname);
                    }
                    public void Clear()
                    {
                        Certificate.Clear();
                    }
                    public void Refresh()
                    {
                        Clear();
                        Check();

                        if (Exists)
                        {
                            SetStoreLocation();

                            foreach (System.IO.FileInfo file in new System.IO.DirectoryInfo(Fullname).GetFiles())
                            {
                                Certificate.Add(new Entry((uint)Certificate.Count, file, this));
                            }
                        }
                    }
                }
            }

            public class Domain : Core.Platform.Logical.Domain
            {
                public Domain() { } 
                public Domain(string name, string sid, string principal, string dc, string basedn)
                {
                    Assign(name, sid, principal, dc, basedn);
                }
                public void Assign(string name, string sid, string principal, string dc, string baseDn)
                {
                    Name = name;
                    SetSid(sid);

                    Principal = principal;
                    Dc        = dc;
                    BaseDn    = baseDn;
                }
                public void Clear()
                {
                    Name             = null;
                    Sid              = null;
                    Rid              = null;
                    AccountDomainSid = null;
                    BinaryLength     = null;

                    Principal        = null;
                    Dc               = null;
                    BaseDn           = null;
                }
                public override string ToString() => Sid;
            }

            public class Manager : Core.Interop.Security
            {
                [DllImport("libc")]
                public static extern uint geteuid();
                [DllImport("libc")]
                private static extern uint getegid();

                private Func<string, object>             Bridge { get; set; }
                public Domain                            Domain { get; set; }
                public List<Role>                          Role { get; set; }
                public List<Identity>                  Identity { get; set; }
                public List<Claim>                        Claim { get; set; }

                private Dictionary<string, List<string>> ClaimMap = new();
                public Manager(Func<Core.Console.Controller> console, Func<string, object> bridge) : base(console)
                {
                    Bridge     = bridge;

                    Role       = new List<Role>();
                    Identity   = new List<Identity>();
                    Claim      = new List<Claim>();
                }
                public Process.Manager             ProcessManager() =>       (Process.Manager)Bridge("Process");
                public Configuration.Manager ConfigurationManager() => (Configuration.Manager)Bridge("Configuration");
                public FileSystem.Manager       FileSystemManager() =>    (FileSystem.Manager)Bridge("Configuration");
                public override void LoadDependencies()
                {
                    var process = (Process.Manager)Bridge("Process");

                    foreach (string name in System.Enum.GetNames(typeof(Dependency)))
                        process.Add("Security", name, name, process.Run("command", $"-v {name}"));
                }
                public void Prime()
                {
                    // ResolveAccountList();
                    // ResolveDomain();
                    // ResolveStoreList();
                    // ResolveReferenceList();
                    // ResolveRoleList();
                    // ResolveIdentityList();
                    // ResolveClaimList();
                    // ResolveContext();
                }
                public override void Initialize()
                {
                    Initialize(null);
                }
                public override void Initialize(Core.Platform.Security.Credential credential)
                {
                    RefreshAccounts("Local");

                    var     process = ProcessManager();
                    uint     userid = GetUserId();

                    Update(0, "Requesting [~] (Security) Administrative access");

                    if (credential == null)
                        ValidateCredential();

                    else if (credential != null)
                    {
                        var account = GetAccount(credential.Username);

                        if (account == null)
                        {
                            Update(-1, $"Exception [!] Invalid account: {credential.Username}");
                            return;
                        }

                        if (account != null && account?.Uid != null)
                        {
                            userid  = (uint)account.Uid;
                            ValidateCredential(credential);
                        }
                    }

                    if (!process.Sudo.Valid)
                        process.Sudo.ApplyCode(userid == 0 ? 0 : 1);

                    if (!process.Sudo.Valid)
                        Update(-1, "Denied [!] (Security) Administrative access");
                    else
                        Update(1, "Granted [+] (Security) Administrative access");
                }
                public override void ValidateCredential()
                {
                    ValidateCredential(Environment.UserName);
                }
                public override void ValidateCredential(string username)
                {
                    var     process = ProcessManager();

                    bool       pass = false;
                    int       limit = 0;

                    while (limit < 3 && !pass)
                    {
                        Update(0, $"Attempt {limit + 1 }/3");

                        SetCredential(username);

                        process.VerifySudoCredential();

                        pass = process.Sudo.Accepted && process.Sudo.Valid;

                        if (!pass)
                            Update(-1, "Exception [!] Invalid password");

                        limit ++;
                    }

                    if (!pass)
                        Update(-1, "Denied [!] Invalid password");
                    else
                        Update(1, $"Accepted [+] Username: {username}");
                }
                public override void ValidateCredential(string username, string password)
                {
                    var secure = new SecureString();
                    foreach (char c in password)
                        secure.AppendChar(c);

                    secure.MakeReadOnly();

                    ValidateCredential(new Core.Platform.Security.Credential(username, secure));
                }
                public override void ValidateCredential(string username, SecureString securestring)
                {
                    ValidateCredential(new Core.Platform.Security.Credential(username, securestring));
                }
                public override void ValidateCredential(Core.Platform.Security.Credential credential)
                {
                    var process  = ProcessManager();

                    Credential   = credential;

                    process.VerifySudoCredential();

                    bool pass = process.Sudo.Accepted && process.Sudo.Valid;

                    if (!pass)
                        Update(-1, "Denied [!] Invalid password");
                    else
                        Update(1, $"Accepted [+] Username: {credential.Username}");
                }
                public string SidBase64(string sidbase64)
                {
                    byte[]       b = System.Convert.FromBase64String(sidbase64);

                    if (b.Length < 8 || b.Length < 8 + (b[1] * 4))
                    {
                        Update(-10, "Exception [!] Invalid SID data");
                        return null;
                    }

                    // IdentifierAuthority is 6 bytes, big-endian
                    long     iauth = (long)b[2] << 40 | (long)b[3] << 32 |(long)b[4] << 24 | (long)b[5] << 16 |(long)b[6] << 8 | (long)b[7];
                    var  sauthlist = new List<uint>();

                    int    off = 8;
                    for (int i = 0; i < (uint)b[1]; i++)
                    {
                        // Each subauthority is 4 bytes, little-endian
                        uint sauth = (uint)b[off] | (uint)b[off + 1] << 8 | (uint)b[off + 2] << 16 | (uint)b[off + 3] << 24;
                    
                        sauthlist.Add(sauth);
                        off += 4;
                    }

                    // Build SID string
                    string sid = $"S-{(uint)b[0]}-{iauth}";
                    foreach (uint sa in sauthlist)
                        sid += $"-{sa}";

                    return sid;
                }
                public override void ResolveDomain()
                {
                    Update(-10, "Attempting [~] Domain Resolution");
                    Domain = null;
                    try
                    {
                        var process = ProcessManager();

                        string output;
                        Match   match;

                        // ensure dependencies exist
                        var sssctl     = process.GetDependency("Security", "sssctl");
                        var kinit      = process.GetDependency("Security","kinit");
                        var klist      = process.GetDependency("Security","klist");
                        var ldapsearch = process.GetDependency("Security","ldapsearch");

                        if (!sssctl.Exists)
                        {
                            Update(-10, "Exception [!] sssctl not installed");
                            return;
                        }
                     
                        if (!kinit.Exists)
                        {
                            Update(-10, "Exception [!] kinit not installed");
                            return;
                        }

                        if (!klist.Exists)
                        {
                            Update(-10, "Exception [!] klist not installed");
                            return;
                        }

                        if (!ldapsearch.Exists)
                        {
                            Update(-10, "Exception [!] ldapsearch not installed");
                            return;
                        }

                        Update(10, "Confirmed [+] Domain Resolution <possible>");

                        // get (domain/list)
                        sssctl.Argument = "domain-list";
                        sssctl.Admin    = true;

                        output          = process.Start(sssctl);
                        if (string.IsNullOrWhiteSpace(output))
                        {
                            Update(-10, "Exception [!] Domain Resolution <empty>");
                            return;
                        }

                        string domain     = output.Split('\n').Select(l => l.Trim()).FirstOrDefault(l => l.Length > 0);
                        string principal  = $"{Environment.GetEnvironmentVariable("HOSTNAME")}$@{domain.ToUpper()}";

                        Update(10, $"Locate [~] Domain: {domain}, Principal: {principal}");

                        sssctl.Argument   = $"domain-status {domain}";
                        output            = process.Start(sssctl);
                        
                        string dc         = output.Split('\n').Select(l => l.Trim())
                            .Where(l      => l.StartsWith("AD Domain Controller:", StringComparison.OrdinalIgnoreCase))
                            .Select(l     => l.Substring("AD Domain Controller:".Length).Trim()).FirstOrDefault();

                        Update(10, $"Located [+] AD Domain Controller: {dc}");

                        // KInit/KList
                        if (!System.IO.File.Exists("/etc/krb5.keytab"))
                        {
                            Update(-10, "Exception [!] Keytab (/etc/krb5.keytab) not found");
                            return;
                        }

                        try
                        {
                            Update(10, $"Querying [~] Principal: {principal}");

                            kinit.Argument = $"-k {principal}";
                            kinit.Admin    = true;
                            process.Start(kinit);
                        }
                        catch
                        {
                            Update(-10, $"Exception [!] Unable to log in using {principal}");
                            return;
                        }

                        Update(10, $"Querying [~] Domain Controller: {dc}, Principal: {principal}");
                        klist.Admin        = true;
                        output             = process.Start(klist);

                        if (string.IsNullOrWhiteSpace(output))
                        {
                            Update(-10, "Failed [!] klist returned null");
                            return;
                        }

                        match  = Regex.Match(output, @"(?<=Default principal:\s*)(.*)");

                        if (!match.Success || match.Value.Trim() != principal)
                        {
                            Update(-10, $"Exception [!] Machine Principal '{principal}' not found");
                            return;
                        }

                        // query ldap
                        Update(10, $"Querying [~] Domain: {domain}, Sid: <LDAP SID>");
                        string basedn  = string.Join(",", domain.Split('.', StringSplitOptions.RemoveEmptyEntries).Select(p => $"DC={p}"));

                        ldapsearch.Argument  = $"-LLL -H ldap://{dc} -Y GSSAPI -N -b {basedn} -s base (objectClass=domain) objectSid";
                        ldapsearch.Admin     = true;
                        output               = process.Start(ldapsearch);

                        if (string.IsNullOrWhiteSpace(output))
                        {
                            Update(-10, $"Failed [!] ldapsearch for '{ldapsearch.Argument}'");
                            return;
                        }

                        match = Regex.Match(output, @"^objectSid::\s*(.*)$", RegexOptions.Multiline);

                        if (!match.Success)
                        {
                            Update(-10, $"Exception [!] Domain SID not found");
                            return;
                        }

                        string    sid = SidBase64(match.Groups[1].Value.Trim());

                        Update(10, $"Resolved [+] Domain: {domain}, Sid: {sid}, Principal: {principal}, Dc: {dc}, BaseDn: {basedn}");

                        Domain        = new Domain(domain, sid, principal, dc, basedn);

                        if (Domain != null)
                            Update(1, $"Domain [+] Name: {Domain.Name}, SID: {Domain.Sid}");
                        else
                            Update(-10, "Domain [!] Not found");
                    }
                    catch
                    {
                        Update(-10, "Domain [!] Not found");
                        return;
                    }
                }
                public void AddStore(string displayname, string fullname)
                {
                    if (string.IsNullOrWhiteSpace(displayname))
                    {
                        Update(-10, "Exception [!] Store name cannot be null or empty");
                        return;
                    }
                    else if (Store.Any(e => e.DisplayName == displayname))
                    {
                        Update(-10, $"Exception [!] Store '{displayname}' already exists.");
                        return;
                    }
                    else
                    {
                        var store = new Certificate.Store((uint)Store.Count, displayname, fullname);

                        if (store != null)
                            Store.Add(store);
                    }
                }
                public override void ResolveStoreList()
                {
                    Store.Clear();

                    AddStore("System CA", "/etc/ssl/certs");
                    AddStore("Local CA", "/usr/local/share/ca-certificates");
                    AddStore("User NSSDB", $"{Environment.GetFolderPath(Environment.SpecialFolder.UserProfile)}/.pki/nssdb");
                }
                public override void ResolveReferenceList()
                {
                    GetReference();

                    if (Domain == null || string.IsNullOrEmpty(Domain.AccountDomainSid))
                    {
                        Update(-10, "Missing [!] Domain.AccountDomainSid");
                        return;
                    }

                    foreach (var r in Reference)
                    {
                        r.Identifier = new Identifier(r.Name, r.Value.Replace(@"S-1-5-21-domain", Domain.AccountDomainSid));
                    }
                }
                private string Extract(string block, string pattern)
                {
                    Match mx = Regex.Match(block, pattern, RegexOptions.Multiline);

                    return (mx.Success) ? mx.Groups[1].Value : null;
                }
                public string ExtractDomainFromDn(string dn)
                {
                    return string.Join(".", dn.Split(',').Where(p => p.StartsWith("DC=")).Select(p => p.Substring(3)));
                }
                public override void RefreshAccounts(string type)
                {
                    var process   = (Process.Manager)Bridge("Process");
                    var ldapsearch = process.GetDependency("Security", "ldapsearch");

                    Account.Clear();

                    if (type == "All" || type == "Local")
                    {
                        // Local accounts
                        Update(50, "Resolving [~] Local Unix Accounts");

                        foreach (string line in System.IO.File.ReadAllLines("/etc/passwd"))
                        {
                            var item = new Account((uint)Account.Count, line);
                            
                            if (item.Uid == 0)
                                item.SetAccountType(Core.Platform.Security.AccountType.LocalSystem);
                            else if (item.Uid < 1000)
                                item.SetAccountType(Core.Platform.Security.AccountType.LocalService);
                            else
                                item.SetAccountType(Core.Platform.Security.AccountType.User);

                            Account.Add(item);
                        }
                    }

                    if (type == "All" || type == "Domain")
                    {
                        // Domain accounts
                        if (Domain != null && ldapsearch != null)
                        {
                            Update(50, "Resolving [~] Domain Accounts");

                            ldapsearch.Argument = $"-LLL -H ldap://{Domain.Dc} -Y GSSAPI -N -b {Domain.BaseDn} (objectClass=user) sAMAccountName cn dn userPrincipalName objectSid";
                            ldapsearch.Admin    = true;

                            string output = process.Start(ldapsearch);
                            if (string.IsNullOrWhiteSpace(output))
                            {
                                Update(-20, "Warning [!] LDAP user enumeration returned empty");
                                return;
                            }

                            List<string>   blocks = new List<string>();
                            StringBuilder current = new StringBuilder();

                            foreach (string raw in output.Split('\n'))
                            {
                                string line = raw.TrimEnd();

                                if (Regex.IsMatch(line, @"^\s*$"))
                                {
                                    if (current.Length > 0)
                                    {
                                        blocks.Add(current.ToString());
                                        current.Clear();
                                    }
                                }

                                if (Regex.IsMatch(line, @"^\s+.*"))
                                {
                                    current.Append(line.Trim());
                                }
                                else
                                {
                                    current.AppendLine(line.Trim());
                                }
                            }

                            if (current.Length > 0)
                                blocks.Add(current.ToString());

                            foreach (string block in blocks)
                            {
                                string       dn = Extract(block, @"^dn:\s*(.+)$");
                                if (dn == null)
                                    continue;

                                string     name = Extract(block, @"^cn:\s*(.+)$");
                                string      sam = Extract(block, @"^sAMAccountName:\s*(.+)$");
                                string      upn = Extract(block, @"^userPrincipalName:\s*(.+)$");
                                string    sid64 = Extract(block, @"^objectSid::\s*(.+)$");

                                string   domain = ExtractDomainFromDn(dn);

                                Identifier  sid = new Identifier(name, SidBase64(sid64));

                                Account    item = new Account((uint)Account.Count, sam, name, dn, domain, upn, sid);
                                item.SetAccountType(Core.Platform.Security.AccountType.User);

                                Account.Add(item);
                            }
                        }
                    }
                }
                public bool IsInAdminGroup(Core.Platform.Security.Account account)
                {
                    var groups = ResolveAccountGroups(account);
                    return groups.Any(g => g.Name == "sudo" || g.Name == "wheel");
                }
                public List<Identifier> ResolveAccountGroups(Core.Platform.Security.Account account)
                {
                    var process = (Process.Manager)Bridge("Process");
                    var result  = new List<Identifier>();

                    foreach (var groupName in process.Run("id", $"-nG {account.Username}", true).Split(' ', StringSplitOptions.RemoveEmptyEntries))
                    {
                        string[] groupInfo = process.Run("getent", $"group {groupName}", true).Split(':', StringSplitOptions.RemoveEmptyEntries);

                        if (groupInfo.Length >= 3 && int.TryParse(groupInfo[2], out int gid))
                        {
                            result.Add(new Identifier(groupName, (int?)null, gid, (string)null));
                        }
                    }

                    return result;
                }
                public List<Claim> ResolveUserClaims(Core.Platform.Security.Account account, List<Identifier> groups)
                {
                    var claims = new List<Claim>();

                    claims.Add(new Claim("uid", account.Uid.ToString()));
                    claims.Add(new Claim("gid", account.Gid.ToString()));

                    foreach (var g in groups)
                        claims.Add(new Claim("group", g.Name));

                    return claims;
                }
                public override void ResolveIdentityList()
                {
                    Identity.Clear();

                    foreach (var account in Account)
                    {
                        var roles    = GetRolesForUser(account.Username);
                        bool isAdmin = roles.Any(r => r.Name == "sudo" || r.Name == "wheel");

                        Identity.Add(new Linux.Security.Identity(account, roles, isAdmin));
                    }
                }
                public override void ResolveRoleList()
                {
                    Role.Clear();

                    foreach (string line in System.IO.File.ReadAllLines("/etc/group"))
                    {
                        Role.Add(new Role(line));
                    }
                }
                public Certificate.Store CreateStore(string displayname, string fullname)
                {
                    if (!Store.Any(e => e.DisplayName == displayname))
                        return new Certificate.Store((uint)Store.Count, displayname, fullname);
                    else
                        return null;
                }
                public Principal CreatePrincipal(Core.Platform.Security.Account account, Identity identity, List<string> claims)
                {
                    int uid        = account.Uid.HasValue ? (int)account.Uid.Value : 0;
                    int gid        = account.Gid.HasValue ? (int)account.Gid.Value : 0;

                    return new Principal
                    {
                        Account    = account,
                        Identifier = account.Sid,
                        Role       = identity.Role,
                        Claim      = claims.Select(c => new Core.Platform.Security.Claim { Type  = "role", Value = c }).ToList()
                    };
                }
                public override void ResolveClaimList()
                {
                    ClaimMap.Clear();

                    foreach (var id in Identity)
                    {
                        var list = new List<string>();

                        foreach (var role in Role)
                            if (role.Members.Contains(id.Name))
                                list.Add(role.Name);

                        ClaimMap[id.Id] = list;
                    }
                }
                public override void ResolveContext()
                {
                    // Debug("Checking [~] Current User Id");
                    int uid             = (int)GetUserId();

                    // Debug("Checking [~] Account");
                    var account         = Account.FirstOrDefault(a => a.Uid == uid);
                    if (account == null)
                        return;

                    // Debug("Checking [~] Identity");
                    var identity        = Identity.FirstOrDefault(i => i.Id == uid.ToString());
                    if (identity == null)
                        return;

                    // Debug("Checking [~] Claims");
                    if (!ClaimMap.TryGetValue(identity.Id, out var claimNames))
                        claimNames      = new List<string>();

                    // Debug("Checking [~] Roles");
                    var roles           = Role.Where(r => r.Members.Contains(identity.Name)).ToList();

                    // Debug("Checking [~] Principal");

                    var principal       = CreatePrincipal(account, identity, claimNames);

                    // Debug("Creating [~] Security context");

                    Context             = new Context
                    {
                        Identity        = identity,
                        Principal       = principal,
                        Credential      = (Credential != null) ? Credential : null,
                        Certificate     = new List<Core.Platform.Security.Certificate.Entry>(),

                        IsAdministrator = uid == 0,
                        IsAuthenticated = true,
                        Platform        = "Linux",

                        Domain          = Domain.Name,
                        Username        = identity.Name,
                        UserId          = account.Uid?.ToString() ?? "0",
                        GroupId         = account.Gid?.ToString() ?? "0",
                    };
                }
                public override void Refresh()
                {
                    Initialize();
                    ResolveDomain();
                    ResolveReferenceList();
                    RefreshAccounts("All");
                    ResolveStoreList();
                    ResolveRoleList();
                    ResolveIdentityList();
                    ResolveClaimList();
                    ResolveContext();
                }
                public uint GetUserId()
                {
                    return geteuid();
                }
                public uint GetGroupId()
                {
                    return getegid();
                }
                public Core.Platform.Security.Account GetAccountByUid(int uid)
                {
                    return Account.FirstOrDefault(a => a.Uid == uid) as Linux.Security.Account;
                }
                public List<Role> GetRolesForUser(string username)
                {
                    return Role.Where(r => r.Members.Contains(username)).ToList();
                }
                public bool IsAdmin(string username)
                {
                    var process   = (Process.Manager)Bridge("Process");
                    string output = process.Run("sudo", $"-n -l -U {username}", true);

                    if (string.IsNullOrWhiteSpace(output))
                        return false;

                    return Regex.IsMatch(output, @"\(ALL.*\)\s+(NOPASSWD:\s*)?ALL", RegexOptions.Multiline);
                }
                public void Populate(Core.Platform.Security.Certificate.Entry entry)
                {
                    var process   = (Process.Manager)Bridge("Process");
                    var openssl   = process.GetDependency("Security", "openssl");

                    openssl.Argument = $"x509 -in \"{entry.Fullname}\" -text -noout";
                    openssl.Admin    = true;

                    string raw    = process.Start(openssl);

                    if (string.IsNullOrWhiteSpace(raw))
                        return;

                    entry.Type        = EntryType.Certificate;
                    try
                    {
                        entry.Certificate = new X509Certificate2(entry.Fullname);
                    }
                    catch
                    {
                        entry.Certificate = null;
                    }

                    entry.Thumbprint  = ParseThumbprint(raw);
                    entry.Subject     = ParseField(raw, "Subject:");
                    entry.Issuer      = ParseField(raw, "Issuer:");
                    entry.NotBefore   = new Format.ModDateTime(ParseField(raw, "Not Before:"));
                    entry.NotAfter    = new Format.ModDateTime(ParseField(raw, "Not After :"));
                    entry.HasPrivateKey = System.IO.File.Exists(entry.Fullname.Replace(".crt", ".key"));
                }
                public string ParseThumbprint(string raw)
                {
                    return ParseField(raw, "SHA256 Fingerprint");
                }
                public string ParseField(string raw, string field)
                {
                    var line = raw.Split('\n').FirstOrDefault(l => Regex.IsMatch(l, field));

                    if (line == null) return null;

                    if (field == "SHA256 Fingerprint")
                    {
                        return line.Replace("SHA256 Fingerprint=","").Replace(":","").Trim();
                    }

                    return line.Replace(field, "").Replace(":","").Trim();
                }
            }
        }

        namespace Configuration
        {
            public class Property : Core.Platform.Configuration.Property
            {
                public Property() : base() { }
                public Property(uint index, string name, string value) : base(index, name, value)
                {
                    Index = index;
                    Name  = name;
                    Value = value;
                }
                public override string ToString() => Name;
            }

            public class Manager : Core.Interop.Configuration
            {
                private Func<string, object> Bridge { get; set; }
                public Manager(Func<Core.Console.Controller> console, Func<string, object> bridge) : base(console)
                {
                    Bridge = bridge;
                    Type   = Core.Platform.Configuration.Type.FileSystem;
                }
                public Process.Manager       ProcessManager() =>    (Process.Manager)Bridge("Process");
                public Security.Manager     SecurityManager() =>   (Security.Manager)Bridge("Security");
                public FileSystem.Manager FileSystemManager() => (FileSystem.Manager)Bridge("FileSystem");
                public override void LoadDependencies()
                {
                    // var process = (Process.Manager)Bridge("Process");

                    // string source, string displayname, string name, string fullname
                    // process.Add("Configuration", "stat",  "stat",  process.Run("command", "-v stat"));
                    // process.Add("Configuration", "chown", "chown", process.Run("command", "-v chown"));
                }
                public override void Initialize()
                {
                    Root   = ConfigurationPath();

                    if (!System.IO.Directory.Exists(Root))
                        return;

                    Branch = $"{Root}/{GetLatestVersion()}";
                    if (!System.IO.Directory.Exists(Branch))
                        return;

                    Fullname  = $"{Branch}/config.bin";

                    Refresh();
                }
                private void Construct(string path, bool file)
                {
                    string output;

                    var process  = ProcessManager();
                    var security = SecurityManager();
                    var cred     = security.Credential;

                    if (cred == null || string.IsNullOrEmpty(cred.Username) || cred.Password == null)
                    {
                        Update(-1, $"Exception [!] Invalid (credential/password)");
                        return;
                    }

                    string owner = $"{cred.Username}:{cred.Username}";

                    var     stat = process.GetDependency("FileSystem",  "stat");
                    var    chown = process.GetDependency("FileSystem", "chown");

                    if (file)
                    {
                        if (!System.IO.File.Exists(path))
                        {
                            using (var fs = System.IO.File.Create(path)) { }
                        }
                    }
                    else
                    {
                        if (!System.IO.Directory.Exists(path))
                            System.IO.Directory.CreateDirectory(path);
                    }

                    stat.Argument = $"-c %U {path}";
                    output        = process.Start(stat);

                    if (stat.ExitCode != 0 || output.Trim() != cred.Username)
                    {
                        chown.Argument = $"{owner} {path}";
                        chown.Admin    = true;

                        output         = process.Start(chown);

                        if (chown.ExitCode != 0)
                        {
                            Update(-10, $"Exception [!] Ownership failed: '{path}'");
                            return;
                        }
                    }
                }
                public override void Install(Core.Module.Template template)
                {
                    Construct(Root, false);
                    Construct(Branch, false);

                    Create();

                    Clear();

                    var pso = System.Management.Automation.PSObject.AsPSObject(template);

                    foreach (var prop in pso.Properties)
                        Add(prop.Name, prop.Value.ToString() ?? "");

                    Write();

                    Refresh();
                }
                public override List<Version> GetVersions()
                {
                    System.IO.DirectoryInfo root = new System.IO.DirectoryInfo(ConfigurationPath());
                    List<Version>       versions = new List<Version>();

                    if (!root.Exists)
                        return versions;

                    foreach (System.IO.DirectoryInfo dir in root.GetDirectories().Where(x => Regex.IsMatch(x.Name, @"^\d{4}\.\d{1,}\.\d{1}$")))
                    {
                        versions.Add(Version.Parse(dir.Name));
                    }

                    return versions;
                }
                public override string ConfigurationPath()
                {
                    string company = CompanyName().ToLower().Replace(" ", "-");
                    string project = ProjectName().ToLower().Replace(" ", "");

                    return $"/var/lib/{company}/{project}";
                }
                public override void Refresh()
                {
                    Check();

                    if (Exists)
                        Read();
                }
                public override void Check()
                {
                    System.IO.FileInfo fi = new System.IO.FileInfo(Fullname);

                    Exists = fi.Exists;

                    if (Exists)
                        Size   = new Format.ByteSize("File", (uint)fi.Length);
                }
                public override void Read()
                {
                    Clear();
                    Check();

                    if (!Exists)
                    {
                        Update(-10, "Exception [!] Config file does not exist");
                        return;
                    }

                    System.IO.FileStream   fs = System.IO.File.OpenRead(Fullname);
                    System.IO.BinaryReader br = new System.IO.BinaryReader(fs);

                    uint count = br.ReadUInt32();
                    uint i     = 0;

                    while (i < count)
                    {
                        uint index        = br.ReadUInt32();

                        uint      nameLen = br.ReadUInt32();
                        byte[]  nameBytes = br.ReadBytes((int)nameLen);
                        string       name = System.Text.Encoding.UTF8.GetString(nameBytes);

                        uint     valueLen = br.ReadUInt32();
                        byte[] valueBytes = br.ReadBytes((int)valueLen);
                        string      value = System.Text.Encoding.UTF8.GetString(valueBytes);

                        Property.Add(new Core.Platform.Configuration.Property(index, name, value));

                        i++;
                    }

                    br.Close();
                    fs.Close();
                }
                public override void Write()
                {
                    Check();
                    if (!Exists)
                        Create();

                    System.IO.FileStream   fs = System.IO.File.Open(Fullname, System.IO.FileMode.Create, System.IO.FileAccess.Write);
                    System.IO.BinaryWriter bw = new System.IO.BinaryWriter(fs);

                    bw.Write((uint)Property.Count);

                    for (int i = 0; i < Property.Count; i++)
                    {
                        Core.Platform.Configuration.Property prop = Property[i];

                        bw.Write(prop.Index);

                        string name       = (prop.Name != null) ? prop.Name : "";
                        byte[] nameBytes  = System.Text.Encoding.UTF8.GetBytes(name);

                        bw.Write((uint)nameBytes.Length);
                        bw.Write(nameBytes);

                        string value      = (System.Convert.ToString(prop.Value) != null) ? System.Convert.ToString(prop.Value) : "";
                        byte[] valueBytes = System.Text.Encoding.UTF8.GetBytes(value);

                        bw.Write((uint)valueBytes.Length);
                        bw.Write(valueBytes);
                    }

                    bw.Close();
                    fs.Close();

                    Check();
                }
                public override void Create()
                {
                    Check();

                    if (Exists)
                    {
                        Update(-10, "Exception [!] Config file already exists");
                        return;
                    }

                    Construct(Fullname, true);

                    Check();
                }
                public override void Remove()
                {
                    Check();

                    if (!Exists)
                    {
                        Update(-10, "Exception [!] Config file does not exist");
                        return;
                    }

                    System.IO.File.Delete(Fullname);

                    Check();
                }
            }
        }

        namespace FileSystem
        {
            public enum Dependency
            {
                du,
                chown,
                chgrp,
                chmod,
            }

            public class Raw : Core.Platform.FileSystem.Raw { }
            
            public class Entry : Core.Platform.FileSystem.Entry
            {
                public Entry() : base() { }
                public Entry(uint index, Raw raw) : base()
                {
                    Index     = index;
                    Type      = raw.IsDirectory ? Core.Platform.FileSystem.Type.Directory : Core.Platform.FileSystem.Type.File;
                    Created   = new Format.ModDateTime(raw.Created);
                    Modified  = new Format.ModDateTime(raw.Modified);

                    Fullname  = raw.Fullname;
                    Name      = raw.Name;
                    Extension = raw.IsDirectory ? "" : System.IO.Path.GetExtension(raw.Fullname).TrimStart('.');
                    Size      = new Format.ByteSize(Type.ToString(), raw.Size);
                    Exists    = true;
                }
                public void Clear() => Bytes = null;
                public void ReadAllBytes()
                {
                    Clear();
                    Bytes     = System.IO.File.ReadAllBytes(Fullname);
                }
                public override string ToString() => Name;
            }

            public class Directory : Core.Platform.FileSystem.Directory
            {
                public Directory(string fullname) : this(fullname, 2, false, null) { }
                public Directory(string fullname, uint mode) : this(fullname, mode, false, null) { }
                public Directory(string fullname, uint mode, bool recurse) : this(fullname, mode, recurse, null) { }
                public Directory(string fullname, uint mode, bool recurse, string filter) : base()
                {
                    Index    = 0;
                    Type     = Core.Platform.FileSystem.Type.Directory;
                    Label    = "";
                    Fullname = fullname;
                    Name     = System.IO.Path.GetFileName(fullname);
            
                    SetMode(mode);
                    SetRecurse(recurse);
                    SetFilter(filter);
            
                    Refresh();
                }
                public void SetLabel(string label)    => Label = label;
                public void SetMode(uint mode)        => Option.Mode    = (Core.Platform.FileSystem.Mode)mode;
                public void SetRecurse(bool recurse)  => Option.Recurse = recurse;
                public void SetFilter(string pattern) => Option.Filter  = pattern;
                public void Check()
                {
                    System.IO.DirectoryInfo di = new System.IO.DirectoryInfo(Fullname);

                    Exists           = di.Exists;
                    if (Exists)
                    {
                        Created      = new Format.ModDateTime(di.CreationTime);
                        Modified     = new Format.ModDateTime(di.LastWriteTime);
                    }
                    else
                    {
                        Created     = null;
                        Modified    = null;
                    }
                }
                public void Clear()
                {
                    Entry.Clear();
                }
                public void Refresh()
                {
                    Clear();
                    Check();
            
                    if (!Exists)
                    {
                        Size = new Format.ByteSize("Directory", 0);
                        return;
                    }
            
                    Regex rx = null;
                    if (!string.IsNullOrEmpty(Option.Filter))
                    {
                        try { rx = new Regex(Option.Filter, RegexOptions.IgnoreCase); } catch { rx = null; }
                    }

                    bool    includeDirs = Option.Mode == Core.Platform.FileSystem.Mode.All || Option.Mode == Core.Platform.FileSystem.Mode.Directory;
                    bool   includeFiles = Option.Mode == Core.Platform.FileSystem.Mode.All || Option.Mode == Core.Platform.FileSystem.Mode.File;
            
                    var raw = Manager.Scan(Fullname, Option.Recurse);
            
                    raw.Sort((a, b) => string.Compare(a.Fullname, b.Fullname, StringComparison.OrdinalIgnoreCase));

                    foreach (var r in raw)
                    {
                        if (r.IsDirectory)
                        {
                            if (!includeDirs || r.IsReparse)
                                continue;
                        }
                        else if (!includeFiles)
                        {
                            continue;
                        }

                        var e = CreateEntry((uint)Entry.Count, r);

                        if (rx == null || rx.IsMatch(e.Name))
                            Entry.Add(e);
                    }
            
                    Size = Option.Recurse ? GetRecursiveBytes() : GetListBytes();
                }
                public Format.ByteSize GetRecursiveBytes()
                {
                    try
                    {
                        var psi = new System.Diagnostics.ProcessStartInfo
                        {
                            FileName               = "du",
                            Arguments              = $"-sb {Fullname}",
                            RedirectStandardOutput = true,
                            UseShellExecute        = false,
                            CreateNoWindow         = true
                        };
            
                        using (var p = System.Diagnostics.Process.Start(psi))
                        {
                            string  output = p.StandardOutput.ReadToEnd().Trim();
                            string[] parts = output.Split('\t', ' ');
            
                            if (ulong.TryParse(parts[0], out ulong bytes))
                                return new Format.ByteSize("Directory", bytes);
                        }
                    }
                    catch { }
            
                    return Empty();
                }
                protected FileSystem.Entry CreateEntry(uint index, Core.Platform.FileSystem.Raw raw)
                {
                    return new FileSystem.Entry
                    {
                        Index      = index,
                        Type       = raw.IsDirectory ? Core.Platform.FileSystem.Type.Directory : Core.Platform.FileSystem.Type.File,
                        Name       = raw.Name,
                        Fullname   = raw.Fullname,
                        Extension  = raw.IsDirectory ? "" : System.IO.Path.GetExtension(raw.Name).TrimStart('.'),
                        Created    = new Format.ModDateTime(raw.Created),
                        Modified   = new Format.ModDateTime(raw.Modified),
                        Size       = new Format.ByteSize(raw.IsDirectory ? "Directory" : "File", raw.Size),
                        Exists     = true
                    };
                }
                public Format.ByteSize Empty()
                {
                    return new Format.ByteSize("Directory", 0);
                }
                public Format.ByteSize GetListBytes()
                {
                    ulong totalBytes = 0;
            
                    foreach (var entry in Entry)
                    {
                        if (entry.Type == Core.Platform.FileSystem.Type.File)
                            totalBytes += entry.Size.Bytes;
                    }
            
                    return new Format.ByteSize("Directory", totalBytes);
                }
                public override string ToString() => Fullname;
            }

            public class Manager : Core.Interop.FileSystem
            {
                private Func<string, object> Bridge { get; set; }
                [StructLayout(LayoutKind.Sequential)]
                private struct dirent
                {
                    public ulong     d_ino;
                    public long      d_off;
                    public ushort d_reclen;
                    public byte     d_type;

                    [MarshalAs(UnmanagedType.ByValArray, SizeConst = 256)]
                    public byte[]   d_name;
                }
                [StructLayout(LayoutKind.Sequential)]
                public struct timespec
                {
                    public long tv_sec;
                    public long tv_nsec;
                }
                [StructLayout(LayoutKind.Sequential)]
                public struct FileStat
                {
                    public ulong st_dev;
                    public ulong st_ino;
                    public ulong st_nlink;
                    public uint st_mode;
                    public uint st_uid;
                    public uint st_gid;
                    public int __pad0;
                    public ulong st_rdev;
                    public long st_size;
                    public long st_blksize;
                    public long st_blocks;
                    public timespec st_atim;
                    public timespec st_mtim;
                    public timespec st_ctim;
                    public long __reserved0;
                    public long __reserved1;
                    public long __reserved2;
                }
                [DllImport("libc", SetLastError = true)]
                private static extern IntPtr opendir(string name);
                [DllImport("libc", SetLastError = true)]
                private static extern IntPtr readdir(IntPtr dir);
                [DllImport("libc", SetLastError = true)]
                private static extern int closedir(IntPtr dir);
                [DllImport("libc", SetLastError = true)]
                private static extern int stat(byte[] path, out FileStat buf);
                private const byte DT_DIR = 4;
                private const byte DT_LNK = 10;
                public Manager(Func<Core.Console.Controller> console, Func<string, object> bridge) : base(console)
                {
                    Bridge = bridge;
                }
                public Process.Manager             ProcessManager() =>       (Process.Manager)Bridge("Process");
                public Security.Manager           SecurityManager() =>      (Security.Manager)Bridge("Security");
                public Configuration.Manager ConfigurationManager() => (Configuration.Manager)Bridge("Configuration");
                public override void LoadDependencies()
                {
                    var process = ProcessManager();

                    foreach (string name in System.Enum.GetNames(typeof(Dependency)))
                        process.Add("FileSystem", name, name, process.Run("command", $"-v {name}"));
                }
                public override void Initialize()
                {
                    // null for now
                }
                public void SetLocation(string fullname)
                {
                    Location = fullname;
                }
                public static List<Core.Platform.FileSystem.Raw> Scan(string fullname, bool recurse)
                {
                    List<Core.Platform.FileSystem.Raw> results = new();
                    Stack<string>                        stack = new();

                    stack.Push(fullname);

                    while (stack.Count > 0)
                    {
                        string    current = stack.Pop();
                        System.IntPtr dir = opendir(current);

                        if (dir == IntPtr.Zero)
                            continue;

                        try
                        {
                            IntPtr entry;
                            while ((entry = readdir(dir)) != IntPtr.Zero)
                            {
                                var             d = Marshal.PtrToStructure<dirent>(entry);
                                int           len = Array.IndexOf(d.d_name, (byte)0);

                                if (len < 0)
                                    len = d.d_name.Length;

                                string       name = System.Text.Encoding.UTF8.GetString(d.d_name, 0, len);

                                if (name == "." || name == "..")
                                    continue;

                                string pathstring = System.IO.Path.Combine(current, name);
                                
                                bool        isDir = d.d_type == DT_DIR;
                                bool    isReparse = d.d_type == DT_LNK;
                                DateTime  created = DateTime.MinValue;
                                DateTime modified = DateTime.MinValue;
                                ulong        size = 0;
                                byte[]       path = System.Text.Encoding.UTF8.GetBytes(pathstring + "\0");

                                if (stat(path, out var s) == 0)
                                {
                                    size     = (ulong)Math.Max(0, s.st_size);
                                    modified = DateTimeOffset.FromUnixTimeSeconds(s.st_mtim.tv_sec).UtcDateTime;
                                    created  = DateTimeOffset.FromUnixTimeSeconds(s.st_ctim.tv_sec).UtcDateTime;
                                }

                                string fullpath;
                                try
                                {
                                    fullpath = System.IO.Path.GetFullPath(pathstring);
                                }
                                catch (Exception ex)
                                {
                                    Console.WriteLine($"GetFullPath FAILED current=[{current}] name=[{name}] " + $"pathstring=[{pathstring}]");
                                    throw;
                                }

                                results.Add(new Linux.FileSystem.Raw
                                {
                                    Name        = name,
                                    Fullname    = fullpath,
                                    Extension   = isDir ? "" : System.IO.Path.GetExtension(name),
                                    IsDirectory = isDir,
                                    IsReparse   = isReparse,
                                    Size        = size,
                                    Created     = created,
                                    Modified    = modified
                                });

                                // Recurse
                                if (isDir && recurse && !isReparse)
                                    stack.Push(pathstring);
                            }
                        }
                        finally
                        {
                            closedir(dir);
                        }
                    }

                    return results;
                }
                public override Core.Platform.FileSystem.Directory GetDirectory(string path) => GetDirectory(path, 2, false, null);
                public override Core.Platform.FileSystem.Directory GetDirectory(string path, uint mode) => GetDirectory(path, mode, false, null);
                public override Core.Platform.FileSystem.Directory GetDirectory(string path, uint mode, bool recurse) => GetDirectory(path, mode, recurse, null);
                public override Core.Platform.FileSystem.Directory GetDirectory(string path, uint mode, bool recurse, string filter)
                {
                    return new FileSystem.Directory(path, mode, recurse, filter);
                }
                public override void Refresh(string label)
                {
                    var dir = (Linux.FileSystem.Directory)GetResource(label);
                    if (dir == null)
                    {
                        Update(-10, $"Exception [!] Resource label '{label}' does not exist");
                        return;
                    }
                    else
                    {
                        dir.Refresh();
                    }
                }
            }
        }

        namespace Hardware
        {
            public enum Dependency
            {
                lscpu,
                lsblk,
                lsusb,
                lspci,
                dmidecode,
                parted,
                df,
                swapon,
                uname,
            }

            public class Manager : Core.Interop.Hardware
            {
                private Func<string, object> Bridge { get; set; }
                public Manager(Func<Core.Console.Controller> console, Func<string, object> bridge) : base(console)
                {
                    Bridge = bridge;
                }
                public       Process.Manager ProcessManager() =>    (Process.Manager)Bridge("Process");
                public       Network.Manager NetworkManager() =>    (Network.Manager)Bridge("Network");
                public FileSystem.Manager FileSystemManager() => (FileSystem.Manager)Bridge("FileSystem");
                public override void LoadDependencies()
                {
                    var process = ProcessManager();

                    foreach (string name in System.Enum.GetNames(typeof(Dependency)))
                        process.Add("Hardware", name, name, process.Run("command", $"-v {name}"));
                }
                public override void Initialize()
                {
                    Refresh();
                }
                public override void Refresh()
                {
                    Clear();

                    RefreshProcessors();
                    RefreshDisks();
                    RefreshNetworkAdapters();
                }
                public override void RefreshProcessors()
                {
                    var process = ProcessManager();

                    string output = process.Run("lscpu","");

                    Dictionary<string,string> cpu = new();

                    foreach (string line in output.Split('\n'))
                    {
                        if (!line.Contains(':'))
                            continue;

                        string[] item = line.Split(':', 2);

                        cpu[item[0].Trim()] = item[1].Trim();
                    }

                    string  mfr = cpu.ContainsKey("Vendor ID") ? cpu["Vendor ID"] : "Unknown";
                    string name = cpu.ContainsKey("Model name") ? cpu["Model name"] : "Unknown";
                    string  cap = name;
                    uint   core = cpu.ContainsKey("Core(s) per socket") ? Convert.ToUInt32(cpu["Core(s) per socket"]) : 0;
                    uint    log = cpu.ContainsKey("CPU(s)") ? Convert.ToUInt32(cpu["CPU(s)"]) : 0;
                    uint    thr = cpu.ContainsKey("Thread(s) per core") ? Convert.ToUInt32(cpu["Thread(s) per core"]) * core : log;

                    uint speed = 0;

                    if (cpu.ContainsKey("CPU max MHz"))
                    {
                        if (double.TryParse(cpu["CPU max MHz"], out double mhz))
                        {
                            speed = (uint)Math.Round(mhz);
                        }
                    }

                    Processor.Add(new Core.Hardware.Processor((uint)Processor.Count, mfr, name, cap, core, log, thr, "CPU0", "CPU0", speed));
                }
                public override void RefreshDisks()
                {
                    Disk.Clear();

                    var      fs = FileSystemManager();
                    var process = ProcessManager();
                    string   sb = "/sys/block";
                    var     dir = fs.GetDirectory(sb, 1, false, "^sd[a-z]+$");

                    foreach (var entry in dir.Entry)
                    {
                        string   name = entry.Name;
                        string   path = $"{sb}/{name}";
                        string    dev = $"/dev/{name}";

                        // read paths
                        string    ven = fs.GetFileText($"{path}/device/vendor")?.Trim();
                        string    mod = fs.GetFileText($"{path}/device/model")?.Trim();
                        string    ser = fs.GetFileText($"{path}/device/serial")?.Trim();
                        string   wwid = fs.GetFileText($"{path}/device/wwid")?.Trim();
                        string     ro = fs.GetFileText($"{path}/ro")?.Trim();
                        string     sz = fs.GetFileText($"{path}/size").Trim();

                        // partitionstyle and operationalstatus
                        string   part = "Unspecified";
                        string    ops = "Unspecified";
                        if (!string.IsNullOrWhiteSpace(ro)) ops = ro == "1" ? "ReadOnly" : "Online";

                        // size
                        ulong     sec = 0;
                        
                        if (!string.IsNullOrWhiteSpace(sz)) ulong.TryParse(sz, out sec);

                        ulong    size = sec * 512;
                        
                        string    loc = System.IO.Directory.ResolveLinkTarget(path, false).FullName;
                        string    bus = GetBusType(loc);
                        uint       di = (uint)Disk.Count;

                        var    parted = process.GetDependency("parted");
                        var     lsblk = process.GetDependency("lsblk");
                        var        df = process.GetDependency("df");
                        var    swapon = process.GetDependency("swapon");

                        string  p_out = null;
                        string  v_out = null;

                        if (parted.Exists)
                        {
                            parted.Argument = $"-s {dev} print";
                            parted.Admin    = true;

                            p_out           = process.Start(parted);

                            if (!string.IsNullOrWhiteSpace(p_out))
                            {
                                Match match = Regex.Match(p_out, "^Partition Table: (.+)$", RegexOptions.Multiline);

                                if (match.Success)
                                    part = match.Groups[1].Value.Trim();
                            }
                        }

                        var disk = new Core.Hardware.Disk(di, di, dev, ven, mod, size, ser, part, ops, bus, wwid, loc);

                        // process partitions
                        if (!string.IsNullOrWhiteSpace(p_out))
                        {
                            List<string> partitions = p_out.Split('\n').Where(x => Regex.IsMatch(x, @"^\s*\d+")).Select(x => x.Trim()).ToList();

                            foreach (string partition in partitions)
                            {
                                uint   p_index = Convert.ToUInt32(Regex.Match(partition, @"^\d+").Value);
                                string  p_path = $"{path}/{name}{p_index}";
                                bool    p_prim = disk.PartitionStyle == Core.Platform.Hardware.Disk.Partition.Style.GPT;
                                string  p_type = p_prim ? "Primary" : "Unspecified";
                                string  p_name = $"Disk #{di}, Partition #{p_index}";
                                ulong   p_size = Convert.ToUInt64(fs.GetFileText($"{p_path}/size")) * 512;
                                bool    p_boot = Regex.IsMatch(partition, @"\bboot\b");

                                disk.AddPartition(p_index, di, p_type, p_name, p_size, p_boot, p_prim);

                                // process volumes
                                string holders = $"{p_path}/holders";

                                if (!fs.CheckDirectory(holders)) continue;
                                
                                var     v_list = fs.GetDirectory(holders, 1, false, null);

                                foreach (var item in v_list.Entry)
                                {
                                    string  v_name = item.Name;
                                    string  v_path = $"/dev/{v_name}";

                                    uint    v_disk = di;
                                    uint    v_part = p_index;
                                    string   v_lab;
                                    string   v_drv;
                                    string  v_desc;
                                    string    v_fs;
                                    string   v_ser;
                                    ulong   v_size = 0;
                                    ulong   v_used = 0;
                                    ulong   v_free = 0;

                                    if (!lsblk.Exists) continue;

                                    lsblk.Argument = $"-P -f {v_path}";

                                    v_out          = process.Start(lsblk);

                                    if (string.IsNullOrWhiteSpace(v_out)) continue;

                                    MatchCollection matches = Regex.Matches(v_out, @"""([^""]*)""");

                                    if (matches.Count < 8) continue;

                                    v_lab = matches[0].Groups[1].Value;
                                    v_fs  = matches[1].Groups[1].Value;
                                    v_ser = matches[4].Groups[1].Value;
                                    v_drv = matches[7].Groups[1].Value;

                                    if (!Regex.IsMatch(v_drv, @"^\s*$|^\[[^\]]+\]$"))
                                    {
                                        // description, size, used, free
                                        if (!df.Exists) continue;

                                        df.Argument    = $"-B1 {v_drv}";

                                        v_out          = process.Start(df);

                                        if (string.IsNullOrWhiteSpace(v_out)) continue;

                                        string[] lines = v_out.Split('\n', StringSplitOptions.RemoveEmptyEntries);

                                        if (lines.Length < 2) continue;

                                        string[] v_spl = Regex.Split(lines[1].Trim(), @"\s+");

                                        if (v_spl.Length < 4) continue;

                                        v_desc = v_spl[0];
                                        v_size = Convert.ToUInt64(v_spl[1]);
                                        v_used = Convert.ToUInt64(v_spl[2]);
                                        v_free = Convert.ToUInt64(v_spl[3]);
                                    }
                                    else
                                    {
                                        if (!swapon.Exists) continue;

                                        swapon.Argument = "--show --bytes --noheadings";

                                        v_out         = process.Start(swapon);

                                        if (string.IsNullOrWhiteSpace(v_out) || v_out.Length < 1) continue;

                                        string    swap = v_out.Split('\n').FirstOrDefault(x => x.StartsWith(v_path));

                                        if (string.IsNullOrWhiteSpace(swap)) continue;

                                        string[] v_spl = Regex.Split(swap.Trim(), @"\s+");

                                        if (v_spl.Length < 5) continue;

                                        v_desc = v_spl[0];
                                        v_size = Convert.ToUInt64(v_spl[2]);
                                        v_used = Convert.ToUInt64(v_spl[3]);
                                        v_free = v_size - v_used;
                                    }

                                    disk.AddVolume(di, p_index, v_lab, v_drv, v_desc, v_fs, v_name, v_ser, v_size, v_used, v_free);
                                }
                            }
                        }

                        Disk.Add(disk);
                    }
                }
                private string GetBusType(string location)
                {
                    return location.ToLower() switch
                    {
                        var x when Regex.IsMatch(x, @"host\d+\/target\d+:\d+:\d+") => "SCSI",
                        var x when Regex.IsMatch(x, @"nvme\d+")                    => "NVME",
                        var x when Regex.IsMatch(x, @"usb\d+")                     => "USB",
                        var x when Regex.IsMatch(x, @"virtio")                     => "VIRTIO",
                        var x when Regex.IsMatch(x, @"ata\d+")                     => "SATA",
                        _                                                          => "Unknown"
                    };
                }
                public override void RefreshNetworkAdapters()
                {
                    var netman = NetworkManager();

                    // clear both hardware.network and network.interface lists, then populate both from here
                    netman.Interface.Clear();
                    Network.Clear();

                    foreach (var nic in System.Net.NetworkInformation.NetworkInterface.GetAllNetworkInterfaces())
                    {
                        string   sys = $"/sys/class/net/{nic.Name}";
                        string  ifi_ = $"{sys}/ifindex";
                        string  drv_ = $"{sys}/device/driver";
                        string  pci_ = $"{sys}/device/vendor";
                        string  dev_ = $"{sys}/device/device";
                        string  bdf_ = $"{sys}/device";

                        string  type = nic.NetworkInterfaceType.ToString();
                        uint ifindex = 0;
                        string   man = "Unknown";
                        string   svc = "-";
                        string   dev = "-";
                        string   pnp = "-";
                        ulong  speed = (ulong)Math.Max(0, nic.Speed);

                        // ifindex if_
                        if (System.IO.File.Exists(ifi_))
                            uint.TryParse(System.IO.File.ReadAllText(ifi_).Trim(), out ifindex);

                        // driver drv_
                        try
                        {
                            var driver = System.IO.Directory.ResolveLinkTarget(drv_, false);

                            if (driver != null)
                                svc = driver.Name;
                        }
                        catch { }

                        // PCI Vendor pci_
                        if (System.IO.File.Exists(pci_))
                        {
                            string vendor = System.IO.File.ReadAllText(pci_).Trim();
                            man = vendor switch
                            {
                                "0x8086" => "Intel",
                                "0x10ec" => "Realtek",
                                "0x14e4" => "Broadcom",
                                "0x15b3" => "Mellanox",
                                "0x1414" => "Microsoft",
                                _        => vendor
                            };
                        }

                        // Device Id dev_
                        if (System.IO.File.Exists(dev_))
                            dev = System.IO.File.ReadAllText(dev_).Trim();

                        // PCI BDF bdf_
                        try
                        {
                            var device = System.IO.Directory.ResolveLinkTarget(bdf_, false);

                            if (device != null)
                                pnp = device.Name;
                        }
                        catch { }

                        var adapter = new Core.Hardware.NetworkAdapter((uint)Network.Count, nic.Name, ifindex, type, man, nic.GetPhysicalAddress().ToString(), svc, dev, pnp, speed);

                        // adds the adapter to Hardware.Network list
                        Network.Add(adapter);
                        
                        // get network (interface + configuration) stuff for Network.Interface
                        var    iface = new Core.Network.Interface(ifindex, nic.Name, svc, adapter.MacAddress.Value);

                        // consider using nmcli instead? (would require parsing)
                        var    props = nic.GetIPProperties();

                        foreach (var ua in props.UnicastAddresses)
                        {
                            var       af = ua.Address.AddressFamily;
                            uint     ipv = af == System.Net.Sockets.AddressFamily.InterNetwork ? 4u : 6u;
                            var    proto = ipv == 4 ? Core.Platform.Network.Protocol.IPv4 : Core.Platform.Network.Protocol.IPv6;
                            string    ip = ua.Address.ToString();
                            string  mask = ipv == 4 ? ua.IPv4Mask?.ToString() : "";

                            uint  prefix = ipv == 4 ? netman.GetPrefix(proto, mask) : (uint)ua.PrefixLength;

                            string    gw = props.GatewayAddresses.FirstOrDefault(x => x.Address.AddressFamily == af)?.Address?.ToString();
                            string[] dns = props.DnsAddresses.Where(x => x.AddressFamily == af).Select(x => x.ToString()).Distinct().ToArray();
                            bool    dhcp = netman.IsDhcp(nic.Name, ipv);
                            string   srv = dhcp ? netman.GetDhcpServer(nic.Name, ipv) : null;

                            iface.AddConfig(proto, ip, prefix, mask, gw, dhcp, srv, dns);
                        }

                        netman.Interface.Add(iface);

                        Update(10, $"Found [+] Network Adapter: {nic.Name}");
                    }
                }
            }
        }

        namespace Network
        {
            public enum Dependency
            {
                nmcli,
                netstat,
                arp,
                firewalld,
            }

            public class Manager : Core.Interop.Network
            {
                private Func<string, object> Bridge { get; set; }
                public Manager(Func<Core.Console.Controller> console, Func<string, object> bridge) : base(console)
                {
                    Bridge = bridge;
                }
                public Process.Manager       ProcessManager() =>    (Process.Manager)Bridge("Process");
                public Hardware.Manager     HardwareManager() =>   (Hardware.Manager)Bridge("Hardware");
                public Security.Manager     SecurityManager() =>   (Security.Manager)Bridge("Security");
                public FileSystem.Manager FileSystemManager() => (FileSystem.Manager)Bridge("FileSystem");
                public override void LoadDependencies()
                {
                    var process = ProcessManager();

                    foreach (string name in System.Enum.GetNames(typeof(Dependency)))
                        process.Add("Network", name, name, process.Run("command", $"-v {name}"));
                }
                public override void Initialize()
                {

                }
                public override void Refresh()
                {
                    RefreshInterfaces();
                }
                public override void RefreshInterfaces()
                {
                    HardwareManager().RefreshNetworkAdapters();
                }
                public override void RefreshRoutes()
                {

                }
                public override void RefreshFirewall()
                {

                }
                public override void RefreshIp()
                {

                }
                public override void GetNode()
                {
                    
                }
                public override Core.Platform.Network.Interface GetInterface(uint index)
                {
                    return null;
                }
                public override Core.Platform.Network.Route.Entry GetRoute(uint index)
                {
                    return null;
                }
                public bool IsDhcp(string adapter, uint ipv)
                {
                    var process = ProcessManager();
                    var   nmcli = process.GetDependency("nmcli");

                    if (!nmcli.Exists)
                        return false;

                    nmcli.Argument = $"-g ipv{ipv}.method connection show \"{adapter}\"";
                    nmcli.Admin    = true;

                    string output = process.Start(nmcli);

                    return output.Trim().Equals("auto", StringComparison.OrdinalIgnoreCase);
                }
                public string GetDhcpServer(string adapter, uint ipv)
                {
                    var        process = ProcessManager();
                    var     filesystem = FileSystemManager();

                    if (!process.Sudo.Valid)
                        process.VerifySudoCredential();

                    try
                    {
                        string  nwmgmt = "/var/lib/NetworkManager";
                        string    list = process.Run("ls", nwmgmt, true);
                        string[] files = list.Split('\n', StringSplitOptions.RemoveEmptyEntries);
                        string    name = files.FirstOrDefault(x => x.EndsWith($"{adapter}.lease"));

                        if (string.IsNullOrWhiteSpace(name))
                            return null;

                        string   lease = process.Run("cat", $"{nwmgmt}/{name}", true);

                        if (string.IsNullOrWhiteSpace(lease))
                            return null;

                        Match    match = ipv == 4 ? Core.Pattern.Expression.IPv4.Match(lease) : Core.Pattern.Expression.IPv6.Match(lease);
                        string  server = match.Success ? match.Value : null;

                        return server;
                    }
                    catch
                    {
                        return null;
                    }
                }
                public override Core.Network.Host TestConnection(string destination)
                {
                    var host = new Core.Network.Host(Hostname(), destination);

                    ResolveHost(host);

                    Ping(host);

                    return host;
                }
                public override Core.Network.Host ResolveHost(Core.Network.Host host)
                {
                    if (host.IPv4Address != null || host.IPv6Address != null)
                        return host;

                    if (string.IsNullOrWhiteSpace(host.Hostname))
                        return host;

                    var address = System.Net.Dns.GetHostEntry(host.Destination).AddressList
                        .OrderBy(x => x.AddressFamily == System.Net.Sockets.AddressFamily.InterNetwork ? 0 : 1)
                        .FirstOrDefault();

                    if (address == null)
                        return host;

                    uint version = address.AddressFamily == System.Net.Sockets.AddressFamily.InterNetwork ? 4u : 6u;

                    host.SetAddress(version, address.ToString());

                    return host;
                }
                public override void Ping(Core.Network.Host host)
                {
                    try
                    {
                        using var ping = new System.Net.NetworkInformation.Ping();

                        var    ip = host.IPv4Address != null ? host.IPv4Address : host.IPv6Address;
                        var reply = ping.Send(ip.ToString(), 3000);
                        bool flag = reply.Status == System.Net.NetworkInformation.IPStatus.Success;
                        
                        host.Time     = flag ? (uint)reply.RoundtripTime : 0;
                        host.Response = flag ? true : false;
                    }
                    catch
                    {
                        
                    }
                }
                // public override bool Probe(Core.Transfer.Harness.Remote remote)
                // {
                //     
                // }
            }
        }
    }
}
