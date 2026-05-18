import com.ericsson.otp.erlang.*;

public class Bag implements Runnable {
    private final OtpNode node;
    private final OtpMbox mbox;
    private final String erlangNode;
    private final int maxCapacity;
    private int currentVolume;
    private OtpErlangPid robotPid;

    public Bag(OtpNode node, String erlangNode,int maxCapacity) {
        this.node = node;
        this.mbox = node.createMbox("bag");
        this.erlangNode = erlangNode;
        this.maxCapacity = maxCapacity;
        this.currentVolume = 0;
    }

    private void registerGlobally() throws Exception {
        OtpSelf self = new OtpSelf("bag_java", node.cookie());
        OtpPeer peer = new OtpPeer("robot_node@MacBook-Air-Osurkov.local");
        OtpConnection conn = null;
        try {
            conn = self.connect(peer);
            conn.sendRPC("global", "register_name",
                    new OtpErlangObject[] {
                            new OtpErlangAtom("bag"),
                            mbox.self()
                    });
            conn.receiveRPC();
        } finally {
            if (conn != null) conn.close();
        }
    }

    private OtpErlangPid whereis(String name) throws Exception {
        OtpSelf self = new OtpSelf("bag_java", node.cookie());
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
            System.out.println("[bag] Started, robot pid = " + robotPid + ", capacity = " + maxCapacity);

            while (true) {
                OtpErlangObject msg = mbox.receive();
                if (msg instanceof OtpErlangTuple tuple) {
                    OtpErlangObject tag = tuple.elementAt(0);
                    if (tag instanceof OtpErlangAtom atom) {
                        String cmd = atom.atomValue();
                        if ("put".equals(cmd) && tuple.arity() == 2) {
                            OtpErlangPid from = (OtpErlangPid) tuple.elementAt(1);
                            if (currentVolume < maxCapacity) {
                                currentVolume++;
                                System.out.printf("[bag] Trash added, volume %d/%d%n", currentVolume, maxCapacity);
                            }
                            if (currentVolume == maxCapacity) {
                                System.out.println("[bag] Bag is full! Notifying robot");
                                mbox.send(robotPid, new OtpErlangTuple(new OtpErlangObject[] {
                                        new OtpErlangAtom("bag_full"),
                                        mbox.self()
                                }));
                            }
                        } else if ("empty".equals(cmd) && tuple.arity() == 2) {
                            currentVolume = 0;
                            System.out.println("[bag] Emptied");
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}