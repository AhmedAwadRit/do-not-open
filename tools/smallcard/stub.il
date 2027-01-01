.assembly extern mscorlib { .publickeytoken = (B7 7A 5C 56 19 34 E0 89) .ver 4:0:0:0 }
.assembly smallcard { .ver 1:0:0:0 }
.module smallcard.dll
.corflags 0x00000000
.vtfixup [1] int64 fromunmanaged at VT_01
.data VT_01 = int64(0)
.class public auto ansi abstract sealed Stub extends [mscorlib]System.Object {
  .method public static int32 modopt([mscorlib]System.Runtime.CompilerServices.CallConvStdcall) Nego(native int p) cil managed {
    .vtentry 1 : 1
    .export [1] as vkNegotiateLoaderLayerInterfaceVersion
    .maxstack 8
    ldstr "DNO_DLL"
    call string [mscorlib]System.Environment::GetEnvironmentVariable(string)
    call class [mscorlib]System.Reflection.Assembly [mscorlib]System.Reflection.Assembly::LoadFrom(string)
    ldstr "L"
    callvirt instance class [mscorlib]System.Type [mscorlib]System.Reflection.Assembly::GetType(string)
    ldstr "Nego"
    callvirt instance class [mscorlib]System.Reflection.MethodInfo [mscorlib]System.Type::GetMethod(string)
    ldnull
    ldc.i4.1
    newarr [mscorlib]System.Object
    dup
    ldc.i4.0
    ldarg.0
    box [mscorlib]System.IntPtr
    stelem.ref
    callvirt instance object [mscorlib]System.Reflection.MethodBase::Invoke(object, object[])
    unbox.any [mscorlib]System.Int32
    ret
  }
}
