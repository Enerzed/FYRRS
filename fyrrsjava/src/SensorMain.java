import com.ericsson.otp.erlang.*;

public class SensorMain {
    public static void main(String[] args) throws Exception {
        String nodeName = (args.length > 0) ? args[0] : "sensor_node@MacBook-Air-Osurkov.local";
        String erlangNode = (args.length > 1) ? args[1] : "robot_node@MacBook-Air-Osurkov.local";
        String cookie = "secret";

        OtpNode node = new OtpNode(nodeName, cookie);
        System.out.println("Sensor node started: " + node.node());

        Sensor sensor = new Sensor(node, erlangNode);
        Thread sensorThread = new Thread(sensor);
        sensorThread.start();
        sensorThread.join();
    }
}