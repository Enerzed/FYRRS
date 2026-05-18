import com.ericsson.otp.erlang.*;

public class BagMain {
    public static void main(String[] args) throws Exception {
        String nodeName = (args.length > 0) ? args[0] : "bag_node@MacBook-Air-Osurkov.local";
        String erlangNode = (args.length > 1) ? args[1] : "robot_node@MacBook-Air-Osurkov.local";
        String cookie = "secret";
        int capacity = (args.length > 2) ? Integer.parseInt(args[2]) : 3;

        OtpNode node = new OtpNode(nodeName, cookie);
        System.out.println("Bag node started: " + node.node());

        Bag bag = new Bag(node, erlangNode, capacity);
        Thread bagThread = new Thread(bag);
        bagThread.start();
        bagThread.join();
    }
}