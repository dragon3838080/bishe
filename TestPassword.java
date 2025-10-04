import cn.hutool.crypto.digest.DigestUtil;

public class TestPassword {
    public static void main(String[] args) {
        String password = "123456";
        String md5 = DigestUtil.md5Hex(password);
        System.out.println("Password: " + password);
        System.out.println("MD5: " + md5);

        // MD5 of 123456 is: e10adc3949ba59abbe56e057f20f883e
    }
}
