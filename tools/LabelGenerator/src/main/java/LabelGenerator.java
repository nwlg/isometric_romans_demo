import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Iterator;
import java.util.StringTokenizer;
import java.util.stream.Stream;

public class LabelGenerator {

    public static void main(String[] args) throws IOException {

        if (args.length != 2) {
            System.out.println("LabelGenerator <input txt> <output file>");
            System.out.println("<input txt>");
            System.out.println("<output file>");
            System.out.println("LabelGenerator input.txt output.asm");
            System.exit(1);
        }

        new LabelGenerator(args);
    }

    public LabelGenerator(String args[]) throws IOException {

        Path pathFileList = Paths.get(args[0]);
        Stream<String> lines = Files.lines(pathFileList);

        BufferedWriter writer = new BufferedWriter(new FileWriter(args[1]));
        Integer generalIndex = 0;
        writer.write("SPRITE_ID_BASE      equ     " + generalIndex+"\n");
        Iterator<String> itLines = lines.iterator();
        while (itLines.hasNext()) {
            String line = itLines.next();
            if (line.length() > 0) {
                if (line.trim().startsWith("#")) {
                    generalIndex = Integer.valueOf(line.trim().substring(1,line.trim().length()));
                    writer.write("\tassign SPRITE_ID_BASE\t" + generalIndex+"\n");
                } else if (line.trim().startsWith("@")) {
                    StringTokenizer stringTokenizer = new StringTokenizer(line.trim().substring(1, line.trim().length()), ",");
                    if (stringTokenizer.countTokens()!=2) {
                        System.out.println("line:[" + line + "] is not right");
                        System.exit(1);
                    }
                    String baseLabel = stringTokenizer.nextToken();
                    Integer subGroup = Integer.valueOf(stringTokenizer.nextToken());
                    for (Integer i = 0; i<subGroup; i++) {
                        writer.write( baseLabel+"_"+i+"\t\tequ\t\tSPRITE_ID_BASE+"+ generalIndex+"\n");
                        generalIndex++;
                    }
                } else if (line.trim().startsWith("=")) {
                    writer.write(line.trim().substring(1,line.trim().length())+"\t\tequ\t\tSPRITE_ID_BASE+"+ generalIndex+"\n");
                    generalIndex++;
                } else {
                    writer.write(line.trim()+"\n");
                }
            }
        }
        writer.flush();
        writer.close();

    }


}
