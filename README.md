# 图书管理系统（Java Web 实训项目）

基于 Servlet 3.1 + JSP 2.3 + Spring MVC 5.3 + JDBC + MySQL 8 的 B/S 架构管理信息系统，
严格按 Controller — Service — DAO 三层实现，供《Java Web 应用开发实训》验收使用。

## 一、运行环境

| 组件 | 版本要求 | 说明 |
|---|---|---|
| JDK | 8 或 11 | 工程按 1.8 字节码编译，JDK 8/11 均可运行 |
| Tomcat | 9.x | 使用 Servlet 4.0 / JSP 2.3 容器 |
| MySQL | 8.0 | 字符集 utf8mb4，存储引擎 InnoDB |
| Maven | 3.6+ | 依赖管理与 war 打包 |

环境变量需配置：`JAVA_HOME` 指向 JDK 目录，`CATALINA_HOME` 指向 Tomcat 目录，
`%JAVA_HOME%\bin`、Maven 的 `bin`、MySQL 的 `bin` 加入 `PATH`。

## 二、部署步骤

### 0. 可选：先跑一键环境脚本

`tools\一键配置环境.bat` 会自动探测本机 JDK / Maven / Tomcat / MySQL 的实际安装路径
（不写死盘符），校验版本后写入**当前用户**的 `JAVA_HOME`、`MAVEN_HOME`、`CATALINA_HOME`、
`MYSQL_HOME` 和 `PATH`，并可选导入数据库、部署 war、启动 Tomcat。

- 只检测不改动：`powershell -ExecutionPolicy Bypass -File tools\一键配置环境.ps1 -CheckOnly`
- 改动前会把原变量备份到脚本同目录的 `环境变量备份_<时间>.txt`，要还原就按文件里的值改回去
- `tools\检查环境.bat` 是七项自检：JDK、Maven、MySQL 服务与库、Tomcat 版本与端口、
  部署文件、日志中的启动失败、访问测试

### 常规步骤

1. 新环境建库导数据（`library.sql` 会先删同名库并重建，适合首次初始化）：

   ```
   mysql -uroot -p --default-character-set=utf8mb4 < db/library.sql
   ```

   已有数据要保留时，不要重新导入 `library.sql`；只需执行增量升级：

   ```
   mysql -uroot -p < db/upgrade_v2.sql
   mysql -uroot -p < db/upgrade_v3.sql
   mysql -uroot -p < db/upgrade_v4.sql
   mysql -uroot -p < db/upgrade_v5.sql
   ```

   三个脚本都幂等：v2 增加邮箱列，v3 增加身份证号与唯一索引，v4 增加手机号与唯一索引。

2. 修改 `src/main/resources/jdbc.properties` 中的三项，改成目标机器的实际值：

   ```
   jdbc.url=jdbc:mysql://localhost:3306/library_db?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true
   jdbc.username=root
   jdbc.password=你的密码
   ```

3. 打包：

   ```
   mvn clean package
   ```

   产物：`target/library-management.war`

4. 部署并启动：

   ```
   copy target\library-management.war %CATALINA_HOME%\webapps\
   %CATALINA_HOME%\bin\startup.bat
   ```

5. 访问：`http://localhost:8080/library-management/login`

## 三、账号与注册

| 账号 | 密码 | 角色 | 权限 |
|---|---|---|---|
| admin | 123456 | 管理员 | 全部功能 |
| reader001 | Reader1234 | 读者 | 演示账号，绑定读者档案「孟小舟 R000019」；只能查看本人的借阅与罚金 |
| 自助注册 | 自定义 | 读者 | 注册即生成读者档案，只能查看本人的借阅与罚金；借书、还书由管理员办理 |

读者账号只能由「立即注册」产生或被管理员建档，没有普通馆员角色。管理员在「读者管理」中能看到全部读者（含刚注册的），并在「办理借书」里代其借书。

登录页不展示默认账号密码；验收账号仅列在本文档与初始 SQL 中。密码以「随机盐 + SHA-256 迭代 1024 次」存储，不保存明文。

登录页的「立即注册」入口可自助创建账号，新账号固定为**读者**（管理员账号只能由初始化脚本建立）。
注册成功会在同一事务内建立读者档案并绑定账号，管理员在「读者管理」里能立刻看到这位新读者，随后由管理员代其办理借书。
注册规则：

- 账号 4-20 位，以英文字母开头，可含字母、数字、下划线；
- 姓名必须为 2-16 个中文字符，可含少数民族姓名间隔号“·”；
- 身份证号必填，服务端校验 18 位格式、出生日期与末位校验码，一证只能注册一个账号；
- 手机号必填且唯一，11 位中国大陆号码；注册页邮箱输入已移除，旧库 `email` 列保留兼容，不再用于注册；
- 密码 6-20 位，至少包含一个字母与一个数字，两次输入必须一致；
- 页面提供密码强度提示与确认密码即时反馈，服务端再次校验全部规则；
- 新账号不自动登录，注册成功后返回登录页并显示成功提示。

## 四、功能清单

| 模块 | 功能 | 说明 |
|---|---|---|
| 登录与权限 | 登录、退出、会话校验、角色拦截、失败 5 次锁定 10 分钟 | 拦截器 + Session；统一提示「账号或密码错误」 |
| 自助注册 | 注册页、中文姓名、身份证实名校验、手机号必填唯一、密码强度 | 新账号固定为读者；密码加盐哈希入库；一证一号一手机；注册成功自动建立读者档案并写入 t_user.reader_id |
| 图书管理 | 列表、条件查询、分页、新增、修改、删除 | 仅管理员；两个查询条件（书名/作者模糊 + 分类/状态）；删除前校验借阅记录 |
| 读者管理 | 列表、条件查询、分页、新增、修改、删除 | 仅管理员；服务端校验手机号与邮箱；有在借或历史记录时禁止删除 |
| 图书分类 | 列表、新增、修改、删除 | 分类下有图书时禁止删除 |
| 馆藏浏览 | 所有图书只读清单、分类筛选、借出状态标注 | 读者与管理员都能看；标注可借 / 已借出 / 已下架，并显示馆藏与在借册数 |
| 借阅管理 | 管理员代读者借书、还书、条件查询、分页、读者与图书双搜索 | 借还走事务；管理员在借书页选读者（可搜索）与图书（可搜索）；借完的图书自动移除，归还后自动恢复；读者只能查看自己的记录 |
| 逾期与罚金 | 逾期清单、罚金列表、登记缴纳 | 逾期按 0.5 元/天计算，未缴超 10 元暂停借阅 |
| 统计报表 | 分类借阅量、借阅排行、月度趋势、汇总指标 | 仅管理员 |
| 首页看板 | 馆藏、读者、在借、逾期、未缴罚金 | 登录后落地页 |

## 五、目录结构

```
library-management/
├── pom.xml                      Maven 构建与依赖
├── README.md                    本文档
├── db/library.sql               建库、建表、索引、初始化数据
├── db/books_extra.sql           追加图书数据（B0013-B0120）
├── db/upgrade_v2.sql            旧库升级脚本：补充注册所需邮箱字段
├── db/upgrade_v3.sql            旧库升级脚本：补充身份证实名字段
├── db/upgrade_v4.sql            旧库升级脚本：补充注册手机号字段
├── db/upgrade_v5.sql            旧库升级脚本：取消普通馆员、账号绑定读者档案
└── src/main
    ├── java/com/example/library
    │   ├── controller/          控制层：只收参数、调业务、返回视图名
    │   ├── service/             业务层：规则、事务边界（impl 为实现）
    │   ├── dao/                 数据层：JdbcTemplate 参数化 SQL（impl 为实现）
    │   ├── entity/              实体与表单对象（含 RegisterForm），字段与表字段对应
    │   ├── common/              分页封装、业务异常
    │   ├── util/                密码加盐哈希
    │   ├── filter/              统一 UTF-8 编码过滤器
    │   ├── interceptor/         登录拦截器、管理员拦截器
    │   └── exception/           全局异常处理
    ├── resources
    │   ├── applicationContext.xml  数据源、JdbcTemplate、事务
    │   ├── spring-mvc.xml          注解驱动、视图解析、拦截器
    │   ├── jdbc.properties         数据库连接（部署时改这里）
    │   └── logback.xml             日志输出到 logs 目录
    └── webapp
        ├── WEB-INF/web.xml         过滤器、DispatcherServlet、错误页
        ├── WEB-INF/views/          JSP 视图（登录、注册、图书、读者、分类、借阅、报表、错误页）
        └── static/                 本地 Bootstrap、自定义样式、JS 与底图（img/bg-sky.jpg）
```

## 六、数据库设计

6 张表，5 处关联（分类—图书、图书—借阅、读者—借阅、借阅—罚金、读者—罚金、用户—借阅经办），
全部 InnoDB + utf8mb4，主键自增，业务主键唯一，高频字段建索引，状态字段 TINYINT 并带取值注释。

- `t_user` 用户与角色（含唯一身份证号与手机号字段，供实名注册使用；email 列保留兼容历史数据）
- `t_category` 图书分类
- `t_book` 图书（含馆藏与可借册数）
- `t_reader` 读者（含借阅额度）
- `t_borrow` 借阅记录（业务明细，含状态与罚金）
- `t_fine` 罚金记录

## 七、关键实现点

- 分层：Controller 不写 SQL、不写业务规则；事务只在 Service。
- SQL 全参数化：动态条件只拼接 SQL 结构（`WHERE 1 = 1` + `AND ...`），参数一律 `?` 传入。
- 借还事务：`@Transactional(rollbackFor = Exception.class)`，扣库存带 `available_count > 0` 条件防超借，
  归还时用 `status IN (0,2)` 条件防重复归还，任一步失败整体回滚。
- 登录失败计数放在 `REQUIRES_NEW` 独立事务，避免随登录异常回滚丢失。
- 密码加盐哈希，实体返回 Session 前清空密码与盐。
- 字符编码统一过滤，JSP 全部 `pageEncoding="UTF-8"`，MySQL 连接串带 `characterEncoding=utf8`。
- 异常统一进错误页，业务异常带提示不回显堆栈。
- 日志 SLF4J + Logback，按天滚动，不打印密码。
- 注册四重校验：`@Valid` 注解校验 → Service 正则与长度复核 → 身份证校验位与出生日期核验 → 数据库唯一索引兜底；前端 JS 只做体验提示。
- 实名信息：中文姓名、身份证号、手机号均服务端复核；身份证号在日志中只输出掩码，不写入完整号码。
- 会话只允许 Cookie 跟踪（`tracking-mode=COOKIE`），`JSESSIONID` 标记 HttpOnly，避免会话号出现在地址栏或被脚本读取。

## 八、界面说明

界面按后台管理系统的常规做法重做，不引入任何 CDN 或图标库，全部本地文件：

- **页面底图**：登录页与后台统一使用 `static/img/bg-sky.jpg` 蓝色天空照片，固定铺满视口；浅色叠加淡白雾化遮罩，深色叠加深蓝遮罩
- **液态玻璃**：卡片、面板、表格、查询条、侧栏、顶栏均为半透明玻璃，`backdrop-filter: blur(22px) saturate(170%)` 做背景模糊，白色高光描边模拟玻璃棱边，底图可透出
- **配色与结构**：默认浅色——浅蓝灰 + 玻璃容器，统一 CSS 变量管理主色、语义色、圆角与阴影
- **深浅主题**：顶栏与登录/注册页各有切换开关；登录页开关位于系统名正上方；选择写入 localStorage，刷新与换页保持；首帧前应用主题，不会闪白
- **顶栏**：品牌区、主题开关、角色标签、姓名首字母头像、账号、退出按钮
- **侧栏**：按「概览 / 馆藏 / 我的 / 管理员专区」分组，「所有图书」对所有账号开放：读者只有看板和本人的借阅、罚金；管理员专区包含办理借书、借阅管理、罚金管理、逾期清单、读者管理、图书管理、图书分类、统计报表，并等距铺满；激活项有左侧亮条与渐变底
- **首页看板**：欢迎横幅 + 8 项指标卡 + 馆藏健康度进度条 + 待处理事项，全部由后端数据驱动
- **列表页**：卡片化容器、悬停高亮、状态用带圆点的胶囊徽章、空数据用图标占位
- **表单页**：统一圆角与聚焦光圈，必填项红色星标，错误在页面顶部汇总回显
- **登录/注册页**：双栏玻璃卡片；登录页不展示默认账号密码；注册表单提供密码强度与确认提示
- **响应式**：992px 以下侧栏自动收成图标条，1100px 以下登录页转单栏
- **液态玻璃**：菜单、按钮、行内操作使用半透明玻璃底 + 顶部镜面高光 + `backdrop-filter`，悬停按 `cubic-bezier(.34,1.56,.64,1)` 回弹，高光随指针流动
- **动效**：页面淡入、卡片悬停上浮、表格行依次出现，`prefers-reduced-motion` 下全部关闭

截图见仓库 `docs/界面截图/`。

## 九、常见问题


| 现象 | 原因 | 处理 |
|---|---|---|
| 启动报 `ClassNotFoundException: com.mysql.cj.jdbc.Driver` | war 里缺驱动 | 确认 `pom.xml` 的 mysql 依赖未被删除，重新 `mvn package` |
| 页面 404 | 三类原因，见下面「404 排查顺序」 | 按顺序查 |
| 中文乱码 | 库或连接串字符集不对 | 库用 utf8mb4，连接串保留 `characterEncoding=utf8` |
| 列表 500 且日志提示 `alway true condition not allow` | 开了 Druid wall 过滤器 | 本项目已关闭 wall，若自行开启需加白名单 |
| 登录后立刻跳回登录页 | 会话失效 | 检查浏览器是否禁用 Cookie，会话超时 30 分钟 |
| 连接池耗尽 | 并发过高或连接未释放 | 调大 `jdbc.maxActive`，确认无长事务 |

### 404 排查顺序

换机器后最常见的故障就是 404，三种原因按概率排序：

1. **访问地址少了 context**：本项目 context 等于 war 文件名，必须是
   `http://localhost:8080/library-management/login`。访问 `http://localhost:8080/` 是 ROOT 应用，当然 404。
2. **war 没进 webapps 或 Tomcat 没重启**：确认 `%CATALINA_HOME%\webapps\library-management.war` 存在，
   且 8080 端口在监听（`netstat -ano | findstr 8080`）。war 首次部署要解压，等 20 秒再刷新。
3. **数据库连不上导致整个应用没启动**：这是最隐蔽的一种。Tomcat 启动时 Spring 根容器要初始化数据源，
   MySQL 没起、库没导、账号密码错都会让 Context 启动失败，此时访问任何路径都是 404，
   日志（`logs\localhost.<日期>.log`）里能看到 `Context[/library-management]启动失败` 和
   `Connection refused`。本项目已把连接池初始连接数设为 0，数据库不可用时仍能启动并显示
   「数据库访问失败，请依次检查……」的提示页，不会再变成全站 404。

还有一个与环境无关的坑：**Tomcat 10/11 不能用**。从 Tomcat 10 起 Servlet API 换成了 `jakarta.*`，
Spring 5.3 编译的是 `javax.*`，部署上去不是 404 就是 500，必须用 Tomcat 9。


日志位置：`%CATALINA_HOME%\logs\library-management.log`。

## 十、移植到另一台机器

源码不含绝对路径、不依赖外网 CDN、字节码为 1.8，按下面三步即可换机运行：

1. 目标机器装好 JDK 8/11、Tomcat 9、MySQL 8、Maven，配好 `JAVA_HOME` 与 `CATALINA_HOME`；
2. 导入 `db/library.sql`，改 `jdbc.properties` 的 url、账号、密码；
3. `mvn clean package` 后把 war 放进 `webapps` 启动。

## 十一、注释与代码审计

对工程中的 Java、CSS、JavaScript、JSP/XML、SQL 做了自动化检查：

| 文件类型 | 审计范围 | 结果 |
|---|---|---|
| Java | 48 个源码文件中的类与方法 | 缺少注释 0 处 |
| CSS | 2130 行中的样式规则 | 缺少规则注释 0 处 |
| JavaScript | 3 个脚本、484 行 | 缺少语句注释 0 处 |
| JSP/XML | 25 个模板与配置文件中的标签 | 缺少标签注释 0 处 |
| SQL | 801 行建库数据脚本中的语句 | 缺少语句注释 0 处 |

XML 的 `<?xml ...?>` 声明必须位于文件第一行，这是 XML 规范；声明自身已包含版本与编码信息，后续配置节点均有注释。

## 十二、测试与自检记录

已在本机（JDK 11.0.33 / Tomcat 9.0.124 / MySQL 8.0.29）完成以下验证：

- 登录成功、会话保持、退出销毁会话、未登录访问业务页 302 跳登录；
- 连续 5 次密码错误锁定 10 分钟，锁定期内正确密码也被拒；
- 图书/读者/分类增删改查、两条件查询、分页越界回退、页大小切换；
- 借书扣库存、重复借同一本被拒、还书回库存、逾期归还生成 2.50 元罚金；
- 借书时把借阅表改名制造失败，库存回滚未被扣减（事务生效）；
- 读者访问借书表单、还书、逾期、图书、读者、分类、报表均 403，菜单不显示“管理员专区”；
- 管理员看板统计全馆，读者看板只统计本人的借阅与罚金；
- 读者自助注册后立即出现在管理员「读者管理」列表，管理员可代其借书；
- 读者直接 POST `/borrow/save`、`/borrow/return`、`/borrow/fine/pay` 全部返回 403；
- 读者进入「所有图书」能看到全部 120 本，按状态筛选：可借 119、已借出 1、已下架 0，与库中数据一致；
- 删除有借阅记录的图书、有图书的分类均给出提示而非抛异常；
- 表单空书名、错误手机号、错误邮箱均被服务端拦截并回显；
- 注册成功跳转登录并提示「注册成功」，新账号可立即登录，库中密码为 64 位哈希（非明文）、角色为读者，并自动建立读者档案、写入 t_user.reader_id；
- 借书页借书人自动为当前登录账号并显示本人档案；伪造 readerId 提交仍按当前账号借出；搜索“Java”后下拉只剩 4 本匹配图书；借出最后一册后图书从下拉消失，归还后重新出现；
- 注册重复账号、重复手机号、重复身份证、两次密码不一致、弱密码、非法账号名、英文姓名、身份证校验位错误均被拦下并回显原因；
- 中文姓名（含“阿依古丽·买买提”这类带间隔号）、末尾为 X 的身份证号均可正常注册；
- 未登录访问业务页仍 302 跳登录，新注册账号访问报表与删除操作仍 403；
- 深色主题截图整体亮度 41，浅色 244，两套主题互不串色。
