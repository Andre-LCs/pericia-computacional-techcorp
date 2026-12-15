// Lista formato, imports externos, strings e funcoes do programa aberto (somente leitura).
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.address.*;

public class ResumoTechCorp extends GhidraScript {
  @Override protected void run() throws Exception {
    println("FORMATO: " + currentProgram.getExecutableFormat());
    println("LINGUAGEM: " + currentProgram.getLanguageID());
    println("IMAGEBASE: " + currentProgram.getImageBase());
    println("== BLOCOS ==");
    for (var b : currentProgram.getMemory().getBlocks()) println(b.getName()+" "+b.getStart()+" tam="+b.getSize());
    println("== IMPORTS (bibliotecas externas) ==");
    ExternalManager em = currentProgram.getExternalManager();
    for (String lib : em.getExternalLibraryNames()) {
      println("LIB: " + lib);
      var it = em.getExternalLocations(lib);
      while (it.hasNext()) println("   -> " + it.next().getLabel());
    }
    println("== FUNCOES ==");
    int n = 0;
    for (Function f : currentProgram.getFunctionManager().getFunctions(true)) { n++; if (n <= 40) println(f.getName()+" @ "+f.getEntryPoint()); }
    println("TOTAL FUNCOES: " + n);
    println("== STRINGS DEFINIDAS ==");
    int s = 0;
    for (Data d : currentProgram.getListing().getDefinedData(true)) {
      if (d.hasStringValue()) { s++; if (s <= 60) println(d.getAddress()+": "+d.getValue()); }
    }
    println("TOTAL STRINGS: " + s);
  }
}
