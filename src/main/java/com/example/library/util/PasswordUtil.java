package com.example.library.util;

// 导入字符编码工具
import java.nio.charset.StandardCharsets;
// 导入安全随机数
import java.security.SecureRandom;
// 导入消息摘要算法
import java.security.MessageDigest;
// 导入无符号整数转换
import java.util.Base64;

/**
 * 密码工具类：生成随机盐、计算加盐哈希、校验密码。
 * 算法：SHA-256(salt + password) 迭代 1024 次，输出十六进制字符串。
 * 数据库中只保存盐与哈希，不保存明文，满足“密码只存密文”的要求。
 */
public final class PasswordUtil {

    // 迭代次数，增大暴力破解成本
    private static final int ITERATIONS = 1024;
    // 安全随机数生成器，用于生成盐
    private static final SecureRandom RANDOM = new SecureRandom();
    // 十六进制字符表
    private static final char[] HEX = "0123456789abcdef".toCharArray();

    // 工具类不允许实例化
    private PasswordUtil() {
    }

    // 生成 16 位十六进制随机盐
    public static String randomSalt() {
        // 申请 8 字节随机数
        byte[] bytes = new byte[8];
        // 使用安全随机源填充
        RANDOM.nextBytes(bytes);
        // 转为十六进制字符串返回
        return toHex(bytes);
    }

    // 计算加盐哈希
    public static String hash(String rawPassword, String salt) {
        // 参数为空时直接抛异常，避免出现空密码
        if (rawPassword == null || salt == null) {
            // 抛出非法参数异常
            throw new IllegalArgumentException("密码与盐不能为空");
        }
        // 尝试获取 SHA-256 摘要对象
        try {
            // 获取摘要实例
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            // 先对 盐+明文 做一次摘要
            byte[] result = digest.digest((salt + rawPassword).getBytes(StandardCharsets.UTF_8));
            // 循环迭代，进一步增加破解难度
            for (int i = 0; i < ITERATIONS; i++) {
                // 对上一次结果再次摘要
                result = digest.digest(result);
            }
            // 输出十六进制字符串
            return toHex(result);
        } catch (Exception e) {
            // 算法不存在时属于运行环境异常，包装后抛出
            throw new IllegalStateException("密码摘要计算失败", e);
        }
    }

    // 校验明文密码是否与数据库中的哈希一致
    public static boolean matches(String rawPassword, String salt, String storedHash) {
        // 任一参数为空视为不匹配
        if (rawPassword == null || salt == null || storedHash == null) {
            // 返回不匹配
            return false;
        }
        // 按同样规则计算哈希
        String actual = hash(rawPassword, salt);
        // 使用常量时间比较，降低时序侧信道风险
        return constantTimeEquals(actual, storedHash);
    }

    // 常量时间字符串比较
    private static boolean constantTimeEquals(String a, String b) {
        // 长度不同直接返回 false
        if (a.length() != b.length()) {
            // 长度不一致
            return false;
        }
        // 差异累计值
        int diff = 0;
        // 逐字符异或累计
        for (int i = 0; i < a.length(); i++) {
            // 异或结果累加
            diff |= a.charAt(i) ^ b.charAt(i);
        }
        // 差异为 0 表示完全一致
        return diff == 0;
    }

    // 字节数组转十六进制字符串
    private static String toHex(byte[] bytes) {
        // 每个字节对应两个字符
        char[] chars = new char[bytes.length * 2];
        // 遍历字节
        for (int i = 0; i < bytes.length; i++) {
            // 取无符号值
            int v = bytes[i] & 0xFF;
            // 高四位转字符
            chars[i * 2] = HEX[v >>> 4];
            // 低四位转字符
            chars[i * 2 + 1] = HEX[v & 0x0F];
        }
        // 构造字符串
        return new String(chars);
    }

    // 供外部临时生成口令时使用，命令行调试用
    public static void main(String[] args) {
        // 未传入参数时打印用法
        if (args.length == 0) {
            // 提示用法
            System.out.println("用法: java PasswordUtil <明文密码>");
            // 结束
            return;
        }
        // 生成随机盐
        String salt = randomSalt();
        // 打印盐与哈希，便于写入初始化脚本
        System.out.println("salt=" + salt);
        // 打印哈希
        System.out.println("hash=" + hash(args[0], salt));
    }
}
