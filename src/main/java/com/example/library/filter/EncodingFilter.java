package com.example.library.filter;

// 导入 Servlet 过滤器接口
import javax.servlet.Filter;
// 导入过滤器配置对象
import javax.servlet.FilterConfig;
// 导入过滤器链
import javax.servlet.FilterChain;
// 导入 Servlet 异常
import javax.servlet.ServletException;
// 导入请求对象
import javax.servlet.ServletRequest;
// 导入响应对象
import javax.servlet.ServletResponse;
// 导入 IO 异常
import java.io.IOException;

/**
 * 统一字符编码过滤器：解决 POST 请求中文乱码。
 * GET 请求的中文乱码在 Tomcat 8 及以上已由 URIEncoding 处理，
 * 部署时建议在 server.xml 的 Connector 上配置 URIEncoding="UTF-8"。
 */
public class EncodingFilter implements Filter {

    // 请求编码，默认 UTF-8
    private String encoding = "UTF-8";

    // 容器初始化时读取配置参数
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // 读取 web.xml 中的 encoding 参数
        String value = filterConfig.getInitParameter("encoding");
        // 参数非空时覆盖默认值
        if (value != null && !value.trim().isEmpty()) {
            // 保存配置的编码
            this.encoding = value.trim();
        }
    }

    // 每次请求进入时统一设置编码
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        // 设置请求体编码，影响 getParameter 的解码
        request.setCharacterEncoding(encoding);
        // 设置响应编码与内容类型，影响 JSP 输出
        response.setCharacterEncoding(encoding);
        // 继续执行后续过滤器与 Servlet
        chain.doFilter(request, response);
    }

    // 容器销毁时的回调，本过滤器无需释放资源
    @Override
    public void destroy() {
        // 无资源需要释放
    }
}
