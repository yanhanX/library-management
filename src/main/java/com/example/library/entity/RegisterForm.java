package com.example.library.entity;

// 导入非空校验注解
import javax.validation.constraints.NotBlank;
// 导入正则校验注解
import javax.validation.constraints.Pattern;
// 导入长度约束
import javax.validation.constraints.Size;

/**
 * 自助注册表单对象，不直接映射数据库表。
 * 后端再次校验用户名、邮箱、密码与确认密码，不依赖浏览器校验。
 */
public class RegisterForm {

    // 登录账号：4-20 位，英文字母开头，仅允许字母、数字、下划线
    @NotBlank(message = "账号不能为空")
    @Pattern(regexp = "^[A-Za-z][A-Za-z0-9_]{3,19}$", message = "账号需为 4-20 位，以英文字母开头，可含字母、数字、下划线")
    private String username;

    // 姓名：必须为 2-16 个中文字符，可包含少数民族姓名分隔符“·”
    @NotBlank(message = "姓名不能为空")
    @Pattern(regexp = "^[\\u4e00-\\u9fa5·]{2,16}$", message = "姓名需填写 2-16 个中文字符，可包含间隔号“·”")
    private String realName;

    // 身份证号：注册必填，基本格式由注解校验，校验位与出生日期由 IdCardUtil 复核
    @NotBlank(message = "身份证号不能为空")
    @Pattern(regexp = "^[0-9]{17}[0-9Xx]$", message = "身份证号需为 18 位，最后一位可为数字或 X")
    private String idCard;

    // 手机号：注册必填，11 位中国大陆手机号
    @NotBlank(message = "手机号不能为空")
    @Pattern(regexp = "^1[3-9]\\d{9}$", message = "手机号格式不正确，需为 11 位中国大陆号码")
    private String phone;

    // 登录密码：6-20 位
    @NotBlank(message = "密码不能为空")
    @Size(min = 6, max = 20, message = "密码长度需为 6-20 位")
    private String password;

    // 确认密码：在 Service 中与 password 比较
    @NotBlank(message = "请再次输入密码")
    private String confirmPassword;

    // 获取账号
    public String getUsername() {
        // 返回账号
        return username;
    }

    // 设置账号
    public void setUsername(String username) {
        // 保存账号
        this.username = username;
    }

    // 获取姓名
    public String getRealName() {
        // 返回姓名
        return realName;
    }

    // 设置姓名
    public void setRealName(String realName) {
        // 保存姓名
        this.realName = realName;
    }

    // 获取身份证号
    public String getIdCard() {
        // 返回身份证号
        return idCard;
    }

    // 设置身份证号
    public void setIdCard(String idCard) {
        // 保存身份证号
        this.idCard = idCard;
    }

    // 获取手机号
    public String getPhone() {
        // 返回手机号
        return phone;
    }

    // 设置手机号
    public void setPhone(String phone) {
        // 保存手机号
        this.phone = phone;
    }

    // 获取密码
    public String getPassword() {
        // 返回密码以便业务层立即哈希，不记录日志
        return password;
    }

    // 设置密码
    public void setPassword(String password) {
        // 保存密码
        this.password = password;
    }

    // 获取确认密码
    public String getConfirmPassword() {
        // 返回确认密码
        return confirmPassword;
    }

    // 设置确认密码
    public void setConfirmPassword(String confirmPassword) {
        // 保存确认密码
        this.confirmPassword = confirmPassword;
    }
}
