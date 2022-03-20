import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.awt.image.DataBufferByte;
import java.io.BufferedWriter;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.*;
import java.util.stream.Stream;

public class SpriteLocator {

    public final Integer PIVOT_START_INDEX = 16;
    public final Integer PIVOT_END_INDEX = 17;
    public final Integer ISO_CENTRE_INDEX = 18;
    public final Integer GROUP_START_INDEX = 32;
    public final Integer SUBGROUP_START_INDEX = 19;
    public final Integer SUBSUBGROUP_START_INDEX = 24;



    public static void main(String[] args) throws IOException {

        if (  !(args.length == 3 || args.length == 4)  ) {
            System.out.println("SpriteLocator <input bmp> <group index txt> <output asm file> [x/y constant index]");
            System.out.println("<input bmp>");
            System.out.println("<group index txt>");
            System.out.println("<output asm file>");
            System.out.println("[x/y constant index] default is 0");
            System.out.println("Example:");
            System.out.println("SpriteLocator input.bmp groups.txt output.asm 0");
            System.exit(1);
        }

        new SpriteLocator(args);
    }

    public SpriteLocator(String args[]) throws IOException {
        BufferedImage img = ImageIO.read(new File(args[0]));

        HashMap<Integer, String> subSubGroupHash = new HashMap();
        subSubGroupHash.put(0,"up");
        subSubGroupHash.put(1,"down");
        subSubGroupHash.put(2,"right");
        subSubGroupHash.put(3,"left");

        String xyConstantIndex = "0";

        if (args.length==4) {
            xyConstantIndex = args[3];
        }
        String xConstant = "ISO_SPRITES_X_BASE_" + xyConstantIndex;
        String yConstant = "ISO_SPRITES_Y_BASE_" + xyConstantIndex;



        Path pathFileList = Paths.get(args[1]);
        HashMap<Integer, String> groupsHash = new HashMap();
        int i = 0;
        int subSubgroupLineIndex = 0;
        Stream<String> lines = Files.lines(pathFileList);
        Iterator<String> itLines = lines.iterator();
        while (itLines.hasNext()) {
            String line = itLines.next();
            if (line.length() > 0) {
                if (line.trim().startsWith("#")) {
                    subSubGroupHash.put(subSubgroupLineIndex++, line.substring(1, line.length()));
                } else if (line.trim().startsWith("@")) {
                    StringTokenizer stringTokenizer = new StringTokenizer(line.trim().substring(1, line.trim().length()), ",");
                    if (stringTokenizer.countTokens()!=2) {
                        System.out.println("line:[" + line + "] is not right");
                        System.exit(1);
                    }
                    xConstant = stringTokenizer.nextToken();
                    yConstant = stringTokenizer.nextToken();
                } else {
                    groupsHash.put(i++, line);
                }
            }
        }


        int width = img.getRaster().getWidth();
        int height = img.getRaster().getHeight();

        byte[] data = ((DataBufferByte) img.getRaster().getDataBuffer()).getData();
        List<EntityRectangle> entityRectanglesList = new ArrayList();

        // Search pivots
        for (int y = 0; y<height ; y++) {
            for (int x = 0; x<width ; x++) {
// This is for debugging purposes
                if (x==99 && y==34) {
                    System.out.println("found");
                }
                if (data[y*width+x] == PIVOT_START_INDEX) {
                    EntityRectangle entityRectangle = new EntityRectangle();
                    entityRectangle.setX(x);
                    entityRectangle.setY(y);
                    entityRectanglesList.add(entityRectangle);
                }
            }
        }


        // Search rectangles
        entityRectanglesList.stream().forEach(
                entityRectangle -> {
                    int tmpX = entityRectangle.getX() + 1; //don't deal with yourself
                    int tmpY = entityRectangle.getY();
// This is for debugging purposes
                    if (tmpX==100 && tmpY==34) {
                        System.out.println("found");
                    }
                    int tmpXLimit = width - 1;
                    boolean done = false;
                    while (!done) {
                        if ( (tmpY*width+tmpX) >= width*height ) {
                            System.out.println("Error searching from ["
                                    + entityRectangle.getX() + ","
                                    + entityRectangle.getY() + "]" );
                            System.exit(1);
                        }
                        Integer maxX = checkLocationWithExistentRectangles(tmpX, tmpY, entityRectanglesList);
                        if ( maxX != null  ){
                            tmpXLimit = maxX;
                        }

                        if (data[tmpY*width+tmpX] == PIVOT_START_INDEX) {
                            tmpXLimit = tmpX;
                        }

                        if (data[tmpY*width+tmpX] == PIVOT_END_INDEX) {
                            done = true;
                            entityRectangle.setWidth(tmpX - entityRectangle.getX() + 1 );
                            entityRectangle.setHeight(tmpY - entityRectangle.getY() + 1 );
                            //System.out.println("Found: " +  entityRectangle);
                            if (entityRectangle.getWidth()>128 || entityRectangle.getHeight()>128) {
                                System.out.println("Something is wrong about rectangle: " + entityRectangle);
                                System.exit(1);
                            }
                        }

                        if (tmpX >= tmpXLimit) {
                            tmpY = tmpY + 1;
                            tmpX = entityRectangle.getX();
                        } else {
                            tmpX = tmpX + 1;
                        }
                    }
                }
        );

        // Search isometric centres
        entityRectanglesList.stream().forEach(
                entityRectangle -> {
                    for (int y = entityRectangle.getY(); y < entityRectangle.getY()+entityRectangle.getHeight(); y++) {
                        for (int x = entityRectangle.getX(); x < entityRectangle.getX()+entityRectangle.getWidth(); x++) {
                            if (data[y*width+x] == ISO_CENTRE_INDEX) {
                                entityRectangle.setIsoCentreX(x - entityRectangle.getX() ); //offsets , so no +1
                                entityRectangle.setIsoCentreY(y - entityRectangle.getY() ); //offsets , so no +1
                            }
                        }
                    }
                }
        );


        HashMap<Integer,HashMap<Integer,HashMap<Integer,EntityRectangle>>> groupSubGroupCounters = new HashMap<>();
        Integer maxGroup = 0;

        // Search groups/subgroups
        for (EntityRectangle entityRectangle : entityRectanglesList ){
            Integer groupNumber = data[entityRectangle.getY()*width+entityRectangle.getX()+1]-GROUP_START_INDEX;
            entityRectangle.setGroup(groupNumber);
            if ( groupNumber > maxGroup ) {
                maxGroup = groupNumber;
            }
            Integer subGroupNumber = data[entityRectangle.getY()*width+entityRectangle.getX()+2]-SUBGROUP_START_INDEX;
            entityRectangle.setSubgroup(subGroupNumber);


            if (data[entityRectangle.getY()*width+entityRectangle.getX()+3] != 0 ) {
                entityRectangle.setSubSubgroup(
                        data[entityRectangle.getY()*width+entityRectangle.getX()+3] - SUBSUBGROUP_START_INDEX);
            }
            entityRectangle.setGroupName(groupsHash.get(entityRectangle.getGroup()));

            if (!groupSubGroupCounters.containsKey(entityRectangle.getGroup())) {
                groupSubGroupCounters.put(entityRectangle.getGroup(), new HashMap<Integer,HashMap<Integer,EntityRectangle>>());
            }
            HashMap<Integer,HashMap<Integer,EntityRectangle>> groupCounter = groupSubGroupCounters.get(entityRectangle.getGroup());
            if (!groupCounter.containsKey(entityRectangle.getSubgroup())){
                groupCounter.put(entityRectangle.getSubgroup(), new HashMap<Integer,EntityRectangle>());
            }
            HashMap<Integer,EntityRectangle> indexEntityRectangleMap = groupCounter.get(entityRectangle.getSubgroup());
            indexEntityRectangleMap.put(indexEntityRectangleMap.size(),entityRectangle );
        };

        //entityRectanglesList.stream().forEach(System.out::println);

        if (groupsHash.size() < maxGroup) {
            System.out.println("WARNING!!! More groups are needed. Top group: " + maxGroup);
        }


        // output file
        BufferedWriter writer = new BufferedWriter(new FileWriter(args[2]));

        Iterator<Integer> itGroup = groupSubGroupCounters.keySet().iterator();
        while (itGroup.hasNext()) {

            Integer group = itGroup.next();
            Iterator<Integer> itSubgroup = groupSubGroupCounters.get(group).keySet().iterator();

            while (itSubgroup.hasNext()) {
                Integer subGroup = itSubgroup.next();

                //Iterator counterSubGroupIt = groupSubGroupCounters.get(group).get(subGroup).keySet().iterator();
                Map<Integer,EntityRectangle> subGroupHash = groupSubGroupCounters.get(group).get(subGroup);
                Iterator counterSubGroupIt = sortMap(subGroupHash).keySet().iterator();

                while (counterSubGroupIt.hasNext()) {
                    Integer counterSubGroup = (Integer)counterSubGroupIt.next();
                    EntityRectangle entityRectangle = groupSubGroupCounters.get(group).get(subGroup).get(counterSubGroup);
                    System.out.println(entityRectangle);
                    String finalGroupName;
                    if (entityRectangle.getGroupName() == null) {
                        finalGroupName = String.valueOf(entityRectangle.getGroup());
                    } else {
                        finalGroupName = entityRectangle.getGroupName();
                    }
                    writer.write(finalGroupName
                            + "_" + subSubGroupHash.get(entityRectangle.getSubgroup())
                            + "_"+ entityRectangle.getSubSubgroup() + ":\n");
                    writer.write("\tdw " + xConstant + " + " + entityRectangle.getX()+","
                            +  yConstant + " + " +   entityRectangle.getY() + "\n");
                    writer.write("\tdb "+entityRectangle.getWidth()+","+entityRectangle.getHeight() + "\n");
                    writer.write("\tdb "+(-1*entityRectangle.getIsoCentreX())+","
                            +(-1*entityRectangle.getIsoCentreY()) + "\n");
                    writer.newLine();

                }
            }
        }

        writer.flush();
        writer.close();
    }


    private Integer checkLocationWithExistentRectangles(int locationX, int locationY, List<EntityRectangle> entityRectanglesList){
        for(EntityRectangle rectangle : entityRectanglesList ) {
            if (rectangle.getHeight() != null && checkIfLocationInsideRectangle(locationX, locationY, rectangle)) {
                return rectangle.getX();
            }
        }
        return null;
    }


    private boolean checkIfLocationInsideRectangle(int locationX, int locationY, EntityRectangle rectangleToCheck){
        int x1 = rectangleToCheck.getX();
        int y1 = rectangleToCheck.getY();
        int x2 = rectangleToCheck.getX()+rectangleToCheck.getWidth();
        int y2 = rectangleToCheck.getY()+rectangleToCheck.getHeight();

        return (locationX>x1) && (locationX<x2) && (locationY>y1) && (locationY<y2);
    }


    private Map<Integer,EntityRectangle> sortMap(Map<Integer,EntityRectangle> unsortedMap) {
        List<Map.Entry<Integer,EntityRectangle>> list = new LinkedList<Map.Entry<Integer,EntityRectangle>>(unsortedMap.entrySet());
        Collections.sort(list, new Comparator<Map.Entry<Integer,EntityRectangle>>()
        {
            public int compare(Map.Entry<Integer,EntityRectangle> o1,
                               Map.Entry<Integer,EntityRectangle> o2)
            {
                return o1.getValue().getSubSubgroup().compareTo(o2.getValue().getSubSubgroup());
            }
        });
        // Maintaining insertion order with the help of LinkedList
        Map<Integer,EntityRectangle> sortedMap = new LinkedHashMap<Integer,EntityRectangle>();
        for (Map.Entry<Integer,EntityRectangle> entry : list)
        {
            sortedMap.put(entry.getKey(), entry.getValue());
        }

        return sortedMap;
    }


}
