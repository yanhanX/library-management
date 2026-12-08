package com.example.library.util;

// 导入日期类型
import java.time.DateTimeException;
// 导入本地日期
import java.time.LocalDate;
// 导入日期格式化器
import java.time.format.DateTimeFormatter;

/**
 * 中华人民共和国居民身份证号码校验工具。
 * 校验 18 位格式、有效出生日期与末位校验码，辅助注册实名信息核验。
 * 此处只做身份证号码结构与校验位校验，不连接公安或第三方实名服务。
 */
public final class IdCardUtil {

    // 前 17 位校验权重
    private static final int[] WEIGHTS = {7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2};
    // 模 11 校验码映射表
    private static final char[] CHECK_CODES = {'1', '0', 'X', '9', '8', '7', '6', '5', '4', '3', '2'};
    // 身份证出生日期格式
    private static final DateTimeFormatter BIRTH_FORMAT = DateTimeFormatter.ofPattern("yyyyMMdd");

    // 工具类不允许实例化
    private IdCardUtil() {
    }

    // 清理空格并将末尾 x 统一为大写 X
    public static String normalize(String value) {
        // 空值返回空串
        if (value == null) {
            // 返回空串
            return "";
        }
        // 去掉首尾空格并统一校验位大写
        return value.trim().toUpperCase();
    }

    // 校验身份证号格式、出生日期和校验位
    public static boolean isValid(String value) {
        // 先规范化
        String id = normalize(value);
        // 必须为 17 位数字加数字或 X
        if (!id.matches("^[0-9]{17}[0-9X]$")) {
            // 格式不匹配
            return false;
        }
        // 解析出生日期片段
        LocalDate birthDate;
        try {
            // 第 7-14 位为 yyyyMMdd
            birthDate = LocalDate.parse(id.substring(6, 14), BIRTH_FORMAT);
        } catch (DateTimeException e) {
            // 日期无效
            return false;
        }
        // 出生日期不能晚于今天，也不接受过早的年份
        if (birthDate.isAfter(LocalDate.now()) || birthDate.getYear() < 1900) {
            // 日期范围无效
            return false;
        }
        // 计算前 17 位加权和
        int sum = 0;
        // 遍历每一位
        for (int i = 0; i < 17; i++) {
            // 数字乘以对应权重
            sum += (id.charAt(i) - '0') * WEIGHTS[i];
        }
        // 根据模 11 取得校验码
        char expected = CHECK_CODES[sum % 11];
        // 与最后一位比较
        return expected == id.charAt(17);
    }

    // 返回掩码后的号码，日志或审计展示使用
    public static String mask(String value) {
        // 规范化号码
        String id = normalize(value);
        // 非 18 位时返回固定掩码
        if (id.length() != 18) {
            // 返回不可识别占位
            return "******************";
        }
        // 仅显示首尾各 3 位
        return id.substring(0, 3) + "***********" + id.substring(14);
    }

    // 从身份证号提取出生日期文本
    public static String birthDate(String value) {
        // 规范化号码
        String id = normalize(value);
        // 长度不符时返回空串
        if (id.length() != 18) {
            // 返回空
            return "";
        }
        // 返回 yyyy-MM-dd
        return id.substring(6, 10) + "-" + id.substring(10, 12) + "-" + id.substring(12, 14);
    }

    // 从身份证号提取性别，奇数为男，偶数为女
    public static String gender(String value) {
        // 规范化号码
        String id = normalize(value);
        // 长度不符时返回空串
        if (id.length() != 18) {
            // 返回空
            return "";
        }
        // 第 17 位为顺序码
        int sequence = id.charAt(16) - '0';
        // 奇数为男
        return sequence % 2 == 1 ? "男" : "女";
    }
}
