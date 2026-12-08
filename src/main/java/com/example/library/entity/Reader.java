package com.example.library.entity;

// 导入非空校验注解
import javax.validation.constraints.NotBlank;
// 导入手机号正则注解
import javax.validation.constraints.Pattern;
// 导入长度校验注解
import javax.validation.constraints.Size;
// 导入时间类型
import java.time.LocalDateTime;

/**
 * 读者实体类，与表 t_reader 对应，同时用于表单校验。
 */
public class Reader {

    // 主键
    private Long id;
    // 读者证号
    @NotBlank(message = "读者证号不能为空")
    @Pattern(regexp = "^R\\d{4,}$", message = "读者证号格式为 R 加至少 4 位数字，例如 R0001")
    private String readerNo;
    // 姓名
    @NotBlank(message = "姓名不能为空")
    @Size(max = 32, message = "姓名长度不能超过 32")
    private String name;
    // 性别：1 男，2 女
    private Integer gender;
    // 手机号
    @NotBlank(message = "手机号不能为空")
    @Pattern(regexp = "^1[3-9]\\d{9}$", message = "手机号格式不正确")
    private String phone;
    // 邮箱
    @Pattern(regexp = "^$|^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$", message = "邮箱格式不正确")
    private String email;
    // 读者类型：1 学生，2 教师
    private Integer readerType;
    // 最大可借册数
    private Integer maxBorrow;
    // 状态：1 正常，0 挂失
    private Integer status;
    // 创建时间
    private LocalDateTime createTime;
    // 修改时间
    private LocalDateTime updateTime;
    // 当前在借册数，统计查询得到，不对应表中列
    private Integer borrowingCount;

    // 无参构造
    public Reader() {
    }

    // 获取主键
    public Long getId() {
        // 返回主键
        return id;
    }

    // 设置主键
    public void setId(Long id) {
        // 保存主键
        this.id = id;
    }

    // 获取读者证号
    public String getReaderNo() {
        // 返回证号
        return readerNo;
    }

    // 设置读者证号
    public void setReaderNo(String readerNo) {
        // 保存证号
        this.readerNo = readerNo;
    }

    // 获取姓名
    public String getName() {
        // 返回姓名
        return name;
    }

    // 设置姓名
    public void setName(String name) {
        // 保存姓名
        this.name = name;
    }

    // 获取性别
    public Integer getGender() {
        // 返回性别
        return gender;
    }

    // 设置性别
    public void setGender(Integer gender) {
        // 保存性别
        this.gender = gender;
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

    // 获取邮箱
    public String getEmail() {
        // 返回邮箱
        return email;
    }

    // 设置邮箱
    public void setEmail(String email) {
        // 保存邮箱
        this.email = email;
    }

    // 获取读者类型
    public Integer getReaderType() {
        // 返回类型
        return readerType;
    }

    // 设置读者类型
    public void setReaderType(Integer readerType) {
        // 保存类型
        this.readerType = readerType;
    }

    // 获取最大可借册数
    public Integer getMaxBorrow() {
        // 返回最大可借数
        return maxBorrow;
    }

    // 设置最大可借册数
    public void setMaxBorrow(Integer maxBorrow) {
        // 保存最大可借数
        this.maxBorrow = maxBorrow;
    }

    // 获取状态
    public Integer getStatus() {
        // 返回状态
        return status;
    }

    // 设置状态
    public void setStatus(Integer status) {
        // 保存状态
        this.status = status;
    }

    // 获取创建时间
    public LocalDateTime getCreateTime() {
        // 返回创建时间
        return createTime;
    }

    // 设置创建时间
    public void setCreateTime(LocalDateTime createTime) {
        // 保存创建时间
        this.createTime = createTime;
    }

    // 获取修改时间
    public LocalDateTime getUpdateTime() {
        // 返回修改时间
        return updateTime;
    }

    // 设置修改时间
    public void setUpdateTime(LocalDateTime updateTime) {
        // 保存修改时间
        this.updateTime = updateTime;
    }

    // 获取在借册数
    public Integer getBorrowingCount() {
        // 返回在借册数
        return borrowingCount;
    }

    // 设置在借册数
    public void setBorrowingCount(Integer borrowingCount) {
        // 保存在借册数
        this.borrowingCount = borrowingCount;
    }

    // 便于日志输出
    @Override
    public String toString() {
        // 返回读者摘要
        return "Reader{id=" + id + ", readerNo=" + readerNo + ", name=" + name + "}";
    }
}
