import com.ericsson.otp.erlang.*;

public class Sensor implements Runnable {
    private final OtpNode node;
    private final OtpMbox mbox;
    private final String erlangNode;
    private OtpErlangPid robotPid;

    public Sensor(OtpNode node, String erlangNode) {
        this.node = node;
        this.mbox = node.createMbox("sensor");
        this.erlangNode = erlangNode;
    }

    private void registerGlobally() throws Exception {
        OtpSelf self = new OtpSelf("sensor_java", node.cookie());
        OtpPeer peer = new OtpPeer("robot_node@MacBook-Air-Osurkov.local");
        OtpConnection conn = null;
        try {
            conn = self.connect(peer);
            conn.sendRPC("global", "register_name",
                    new OtpErlangObject[] {
                            new OtpErlangAtom("sensor"),
                            mbox.self()
                    });
            conn.receiveRPC();
        } finally {
            if (conn != null) conn.close();
        }
    }

    private OtpErlangPid whereis(String name) throws Exception {
        OtpSelf self = new OtpSelf("sensor_java", node.cookie());
        OtpPeer peer = new OtpPeer("robot_node@MacBook-Air-Osurkov.local");
        OtpConnection conn = null;
        try {
            conn = self.connect(peer);
            conn.sendRPC("global", "whereis_name",
                    new OtpErlangObject[] { new OtpErlangAtom(name) });
            return (OtpErlangPid) conn.receiveRPC();
        } finally {
            if (conn != null) conn.close();
        }
    }

    @Override
    public void run() {
        try {
            registerGlobally();
            robotPid = whereis("robot");
            System.out.println("[sensor] Started, robot pid = " + robotPid);

            while (true) {
                Thread.sleep(3000);
                System.out.println("[sensor] Trash detected!");
                mbox.send(robotPid, new OtpErlangTuple(new OtpErlangObject[] {
                        new OtpErlangAtom("trash"),
                        mbox.self()
                }));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}