// A Vulkan layer for tests: reports a smaller graphics memory and counts the pieces of memory the game asks for. Nothing here ships with the game.
using System; using System.IO; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Threading;
public static class L {
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate IntPtr GPA(IntPtr o,[MarshalAs(UnmanagedType.LPStr)] string n);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int CI(IntPtr ci,IntPtr al,IntPtr o);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int CD(IntPtr pd,IntPtr ci,IntPtr al,IntPtr o);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate void MP(IntPtr pd,IntPtr p);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int AM(IntPtr d,IntPtr i,IntPtr al,IntPtr m);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate void FM(IntPtr d,ulong m,IntPtr al);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int BI(IntPtr d,ulong im,ulong m,ulong off);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int B2(IntPtr d,uint n,IntPtr p);
  static BI bi; static B2 b2; static HashSet<ulong> images=new HashSet<ulong>();
  static List<Delegate> held=new List<Delegate>(); static Dictionary<string,IntPtr> mine=new Dictionary<string,IntPtr>(), dev=new Dictionary<string,IntPtr>();
  static GPA gipa,gdpa; static IntPtr inst; static AM am; static FM fm; static MP mp,mp2; static long heap; static string log; static object key=new object();
  static Dictionary<ulong,long[]> live=new Dictionary<ulong,long[]>(); static long total,most,mostBytes,alone,refused,small,mid,big; static int limit=4096; static DateTime t0=DateTime.Now;
  static IntPtr Fn(Delegate d){held.Add(d);return Marshal.GetFunctionPointerForDelegate(d);}
  static T As<T>(IntPtr p){return (T)(object)Marshal.GetDelegateForFunctionPointer(p,typeof(T));}
  public static int Nego(IntPtr p){
    long.TryParse(Environment.GetEnvironmentVariable("DNO_HEAP"),out heap); log=Environment.GetEnvironmentVariable("DNO_LOG");
    mine["vkGetInstanceProcAddr"]=Fn(new GPA(Gipa)); mine["vkCreateInstance"]=Fn(new CI(Create)); mine["vkCreateDevice"]=Fn(new CD(Device)); mine["vkGetDeviceProcAddr"]=dev["vkGetDeviceProcAddr"]=Fn(new GPA(Gdpa));
    if(heap>0&&heap<=1024){mine["vkGetPhysicalDeviceProperties"]=Fn(new MP(Prop)); mine["vkGetPhysicalDeviceProperties2"]=mine["vkGetPhysicalDeviceProperties2KHR"]=Fn(new MP(Prop2));}
    mine["vkGetPhysicalDeviceMemoryProperties"]=Fn(new MP(Mem)); mine["vkGetPhysicalDeviceMemoryProperties2"]=mine["vkGetPhysicalDeviceMemoryProperties2KHR"]=Fn(new MP(Mem2));
    dev["vkAllocateMemory"]=mine["vkAllocateMemory"]=Fn(new AM(Alloc)); dev["vkFreeMemory"]=mine["vkFreeMemory"]=Fn(new FM(Free));
    dev["vkBindImageMemory"]=mine["vkBindImageMemory"]=Fn(new BI(Bind)); dev["vkBindImageMemory2"]=dev["vkBindImageMemory2KHR"]=Fn(new B2(Bind2));
    Marshal.WriteInt32(p,16,2); Marshal.WriteIntPtr(p,24,mine["vkGetInstanceProcAddr"]); Marshal.WriteIntPtr(p,32,dev["vkGetDeviceProcAddr"]); Marshal.WriteIntPtr(p,40,IntPtr.Zero);
    var t=new Thread(Tell); t.IsBackground=true; t.Start(); return 0; }
  static IntPtr Gipa(IntPtr o,string n){IntPtr r; if(mine.TryGetValue(n,out r))return r; return gipa==null?IntPtr.Zero:gipa(o,n);}
  static IntPtr Gdpa(IntPtr o,string n){IntPtr r; if(dev.TryGetValue(n,out r))return r; return gdpa(o,n);}
  static IntPtr Link(IntPtr ci,int kind){ var c=Marshal.ReadIntPtr(ci,8); while(c!=IntPtr.Zero&&!(Marshal.ReadInt32(c)==kind&&Marshal.ReadInt32(c,16)==0))c=Marshal.ReadIntPtr(c,8); var l=Marshal.ReadIntPtr(c,24); Marshal.WriteIntPtr(c,24,Marshal.ReadIntPtr(l)); return l; }
  static int Create(IntPtr ci,IntPtr al,IntPtr o){ var l=Link(ci,47); gipa=As<GPA>(Marshal.ReadIntPtr(l,8)); int r=As<CI>(gipa(IntPtr.Zero,"vkCreateInstance"))(ci,al,o); if(r==0){inst=Marshal.ReadIntPtr(o); mp=As<MP>(gipa(inst,"vkGetPhysicalDeviceMemoryProperties")); var q=gipa(inst,"vkGetPhysicalDeviceMemoryProperties2"); if(q==IntPtr.Zero)q=gipa(inst,"vkGetPhysicalDeviceMemoryProperties2KHR"); if(q!=IntPtr.Zero)mp2=As<MP>(q); pr=As<MP>(gipa(inst,"vkGetPhysicalDeviceProperties")); q=gipa(inst,"vkGetPhysicalDeviceProperties2"); if(q==IntPtr.Zero)q=gipa(inst,"vkGetPhysicalDeviceProperties2KHR"); if(q!=IntPtr.Zero)pr2=As<MP>(q);} return r; }
  static int Device(IntPtr pd,IntPtr ci,IntPtr al,IntPtr o){ var l=Link(ci,48); var gi=As<GPA>(Marshal.ReadIntPtr(l,8)); gdpa=As<GPA>(Marshal.ReadIntPtr(l,16)); int r=As<CD>(gi(inst,"vkCreateDevice"))(pd,ci,al,o); if(r==0){var d=Marshal.ReadIntPtr(o); am=As<AM>(gdpa(d,"vkAllocateMemory")); fm=As<FM>(gdpa(d,"vkFreeMemory")); bi=As<BI>(gdpa(d,"vkBindImageMemory")); var q=gdpa(d,"vkBindImageMemory2"); if(q==IntPtr.Zero)q=gdpa(d,"vkBindImageMemory2KHR"); if(q!=IntPtr.Zero)b2=As<B2>(q);} return r; }
  static void Less(IntPtr p){ if(heap<=0)return; int n=Marshal.ReadInt32(p,260); for(int i=0;i<n;i++){ long s=Marshal.ReadInt64(p,264+16*i); if((Marshal.ReadInt32(p,272+16*i)&1)!=0&&s>heap<<20)Marshal.WriteInt64(p,264+16*i,heap<<20);} }
  static MP pr,pr2; static void Prop(IntPtr pd,IntPtr p){pr(pd,p);Marshal.WriteInt32(p,16,1);} static void Prop2(IntPtr pd,IntPtr p){pr2(pd,p);Marshal.WriteInt32(p,32,1);}
  static void Mem(IntPtr pd,IntPtr p){mp(pd,p);Less(p);} static void Mem2(IntPtr pd,IntPtr p){mp2(pd,p);Less(new IntPtr(p.ToInt64()+16));}
  static int Alloc(IntPtr d,IntPtr i,IntPtr al,IntPtr m){ long z=Marshal.ReadInt64(i,16); long a=0; var c=Marshal.ReadIntPtr(i,8); while(c!=IntPtr.Zero){if(Marshal.ReadInt32(c)==1000127001)a=1; c=Marshal.ReadIntPtr(c,8);}
    lock(key){ if(live.Count>=limit){refused++;return -10;} } int r=am(d,i,al,m); lock(key){ if(r!=0)refused++; else {live[(ulong)Marshal.ReadInt64(m)]=new long[]{z,a}; total+=z; alone+=a; if(z<65537)small++; else if(z<(1<<20))mid++; else big++; if(live.Count>most)most=live.Count; if(total>mostBytes)mostBytes=total;} } return r; }
  static int Bind(IntPtr d,ulong im,ulong m,ulong off){ lock(key) images.Add(m); return bi(d,im,m,off); }
  static int Bind2(IntPtr d,uint n,IntPtr p){ lock(key) for(int i=0;i<n;i++) images.Add((ulong)Marshal.ReadInt64(p,24+40*i)); return b2(d,n,p); }
  static void Free(IntPtr d,ulong m,IntPtr al){ lock(key){ long[] v; if(live.TryGetValue(m,out v)){live.Remove(m); images.Remove(m); total-=v[0]; alone-=v[1]; if(v[0]<65537)small--; else if(v[0]<(1<<20))mid--; else big--;} } fm(d,m,al); }
  static double Pics(){ double z=0; foreach(var m in images) if(live.ContainsKey(m)) z+=live[m][0]; return z/1048576.0; }
  static string Sizes(){ var b=new SortedDictionary<int,int>(); foreach(var v in live) if(!images.Contains(v.Key)){ int k=(int)Math.Floor(Math.Log(v.Value[0],2)); int c; b.TryGetValue(k,out c); b[k]=c+1; } string s=""; foreach(var v in b) s+=(v.Key<20?(1<<(v.Key-10))+"K":(1<<(v.Key-20))+"M")+":"+v.Value+" "; return s; }
  static void Tell(){ while(true){ Thread.Sleep(1000); string s; lock(key) s=string.Format("{0,4:0}s pieces {1,5} ({2,5:0} MB) alone {3,5}  up to 64K {4,5}  up to 1M {5,5}  larger {6,4}  most {7,5} ({8:0} MB)  refused {9}  pictures {10} ({11:0} MB)  sizes {12}",(DateTime.Now-t0).TotalSeconds,live.Count,total/1048576.0,alone,small,mid,big,most,mostBytes/1048576.0,refused,images.Count,Pics(),Sizes()); try{File.AppendAllText(log,s+"\r\n");}catch{} } }
}
