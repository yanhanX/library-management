# -*- coding: utf-8 -*-
"""生成《Java Web 应用开发实训》报告 docx，内容基于本项目真实实现。"""
import os
import subprocess
from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.section import WD_SECTION
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

ROOT = r"C:\Users\Administrator\Documents\deepseek-harness\default-workspace\library-management"
SHOTS = os.path.join(ROOT, "docs", "界面截图")
ER = os.path.join(ROOT, "docs", "E-R图.png")
OUT = os.path.join(ROOT, "docs", "实训报告.docx")
MYSQL = r"C:\library-runtime\mysql\bin\mysql.exe"

doc = Document()

# 页面设置：A4，常规页边距
sec = doc.sections[0]
sec.page_width = Cm(21)
sec.page_height = Cm(29.7)
sec.top_margin = Cm(2.4)
sec.bottom_margin = Cm(2.2)
sec.left_margin = Cm(2.8)
sec.right_margin = Cm(2.6)

# 正文样式：宋体小四
normal = doc.styles["Normal"]
normal.font.name = "宋体"
normal.font.size = Pt(12)
normal._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")
normal.paragraph_format.line_spacing = 1.5
normal.paragraph_format.space_after = Pt(0)

for i, size in ((1, 18), (2, 15), (3, 13)):
    st = doc.styles[f"Heading {i}"]
    st.font.name = "黑体"
    st.font.size = Pt(size)
    st.font.bold = True
    st.font.color.rgb = RGBColor(0x1F, 0x2D, 0x5A)
    st._element.rPr.rFonts.set(qn("w:eastAsia"), "黑体")
    st.paragraph_format.space_before = Pt(12)
    st.paragraph_format.space_after = Pt(6)

def p(text="", bold=False, size=12, align=None, indent=True, color=None, space_after=0):
    par = doc.add_paragraph()
    if align is not None:
        par.alignment = align
    if indent:
        par.paragraph_format.first_line_indent = Cm(0.74)
    par.paragraph_format.space_after = Pt(space_after)
    run = par.add_run(text)
    run.bold = bold
    run.font.size = Pt(size)
    run.font.name = "宋体"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")
    if color:
        run.font.color.rgb = color
    return par

def bullet(text):
    par = doc.add_paragraph(style="List Bullet")
    par.paragraph_format.line_spacing = 1.5
    par.paragraph_format.space_after = Pt(0)
    run = par.add_run(text)
    run.font.size = Pt(12)
    run.font.name = "宋体"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")

def code(text):
    par = doc.add_paragraph()
    par.paragraph_format.left_indent = Cm(0.6)
    par.paragraph_format.space_before = Pt(4)
    par.paragraph_format.space_after = Pt(6)
    par.paragraph_format.line_spacing = 1.15
    shd = OxmlElement("w:shd")
    shd.set(qn("w:fill"), "F2F4F8")
    par._p.get_or_add_pPr().append(shd)
    run = par.add_run(text)
    run.font.name = "Consolas"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")
    run.font.size = Pt(9)

def page_break():
    doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)

def caption(text):
    par = doc.add_paragraph()
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.paragraph_format.space_after = Pt(8)
    run = par.add_run(text)
    run.font.size = Pt(10)
    run.font.color.rgb = RGBColor(0x55, 0x5F, 0x73)
    run.font.name = "宋体"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")

def picture(name, width=15.5, cap=None):
    path = os.path.join(SHOTS, name)
    if not os.path.exists(path):
        return
    par = doc.add_paragraph()
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.paragraph_format.space_after = Pt(2)
    par.add_run().add_picture(path, width=Cm(width))
    if cap:
        caption(cap)

def table(headers, rows, widths=None, font_size=9):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr = t.rows[0].cells
    for i, h in enumerate(headers):
        hdr[i].text = ""
        par = hdr[i].paragraphs[0]
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = par.add_run(h)
        run.bold = True
        run.font.size = Pt(font_size)
        run.font.name = "宋体"
        run._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")
        shd = OxmlElement("w:shd")
        shd.set(qn("w:fill"), "E8EEF9")
        hdr[i]._tc.get_or_add_tcPr().append(shd)
    for row in rows:
        cells = t.add_row().cells
        for i, val in enumerate(row):
            cells[i].text = ""
            par = cells[i].paragraphs[0]
            run = par.add_run(str(val))
            run.font.size = Pt(font_size)
            run.font.name = "宋体"
            run._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")
    if widths:
        for row in t.rows:
            for i, w in enumerate(widths):
                row.cells[i].width = Cm(w)
    return t

def add_page_number_footer():
    footer = sec.footer
    par = footer.paragraphs[0]
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = par.add_run()
    fld1 = OxmlElement("w:fldChar"); fld1.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText"); instr.set(qn("xml:space"), "preserve"); instr.text = " PAGE "
    fld2 = OxmlElement("w:fldChar"); fld2.set(qn("w:fldCharType"), "end")
    run._r.append(fld1); run._r.append(instr); run._r.append(fld2)
    run.font.size = Pt(9)

add_page_number_footer()

# ============================ 封面 ============================
for _ in range(4):
    doc.add_paragraph()
p("《Java Web 应用开发实训》", bold=True, size=24, align=WD_ALIGN_PARAGRAPH.CENTER, indent=False)
p("实 训 报 告", bold=True, size=32, align=WD_ALIGN_PARAGRAPH.CENTER, indent=False, space_after=30)
p("图书管理系统", bold=True, size=20, align=WD_ALIGN_PARAGRAPH.CENTER, indent=False, space_after=60)

info = doc.add_table(rows=5, cols=2)
info.alignment = WD_TABLE_ALIGNMENT.CENTER
labels = ["班　　级：", "学　　号：", "姓　　名：", "指导教师：", "完成日期："]
for i, lab in enumerate(labels):
    c0, c1 = info.rows[i].cells
    c0.text = ""
    r = c0.paragraphs[0].add_run(lab)
    r.font.size = Pt(14)
    r.font.name = "宋体"
    r._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")
    c1.text = ""
    r2 = c1.paragraphs[0].add_run("______________________")
    r2.font.size = Pt(14)
    r2.font.name = "宋体"
for row in info.rows:
    row.cells[0].width = Cm(4)
    row.cells[1].width = Cm(8)
page_break()

# ============================ 摘要 ============================
doc.add_heading("摘　要", level=1)
p("本报告记录了一个基于 Servlet 3.1、JSP 2.3、Spring MVC 5.3、JDBC 与 MySQL 8.0 的图书管理系统实训项目。系统采用 B/S 架构和 Controller—Service—DAO 三层结构，围绕图书典藏、读者档案、分类维护、借阅归还、逾期罚金与统计报表展开，完整实现了登录鉴权、角色拦截、条件查询、分页、服务端校验、事务流转和统一异常处理。")
p("项目把“一条链路走通”作为首要目标：页面表单进入控制器，控制器调用业务层，业务层通过 JdbcTemplate 参数化读写数据库，结果回到 JSP 渲染。借书与还书在同一事务内同时修改借阅记录和图书库存，任一步失败整体回滚；密码使用随机盐 + SHA-256 迭代 1024 次存储；普通读者只能查看本人数据，管理员负责全部业务办理。")
p("报告包含需求分析、技术选型、E-R 图与表结构、关键代码、界面截图、测试记录、问题处理和部署说明，用于完整说明设计取舍与实现过程。")
p("关键词：图书管理；Spring MVC；JSP；JDBC；事务；权限控制", bold=True, indent=False)
page_break()

# ============================ 1 需求分析 ============================
doc.add_heading("1　需求分析", level=1)
doc.add_heading("1.1　项目背景", level=2)
p("项目面向本地院校与社区图书室的日常借阅管理。原流程依赖纸质登记，存在图书去向不清、逾期无法追踪、罚金无台账、读者档案重复等问题。系统目标是把典藏、读者、借阅、归还、罚金和统计集中到一个可本地部署的轻量 Web 系统中，降低人工登记成本，保证库存与借阅记录一致。")
doc.add_heading("1.2　角色与职责", level=2)
table(["角色", "职责", "权限边界"], [
    ["管理员", "维护图书、分类、读者档案；代读者办理借书、还书、罚金登记；查看全馆统计", "全部功能"],
    ["读者", "自助注册、登录、查看本人借阅与罚金、浏览馆藏", "不能办理借还，不能进入管理页面"],
], [3.2, 9.5, 4.2])
p("读者注册即生成读者档案并绑定账号，管理员在「读者管理」中能立即看到新读者，随后在「办理借书」中代其借书。")
doc.add_heading("1.3　业务闭环", level=2)
p("核心业务为“注册 → 建档 → 管理员借书 → 归还 → 逾期计费 → 缴费”。借书时校验读者状态、可借额度、未缴罚金、图书在架与库存，成功后新增借阅记录并把可借册数减一；归还时写归还时间、恢复库存，逾期按 0.50 元/天生成罚金。借书与还书均使用事务，失败整体回滚。")
doc.add_heading("1.4　功能需求", level=2)
bullet("登录、退出、会话校验、角色拦截、失败 5 次锁定 10 分钟。")
bullet("图书管理：列表、双条件查询、分页、新增、修改、删除，删除前校验借阅记录。")
bullet("读者管理：列表、双条件查询、分页、新增、修改、删除，删除前校验在借与历史记录。")
bullet("分类管理：列表、双条件查询、分页、新增、修改、删除，分类下有图书时拒绝删除。")
bullet("借阅管理：借书、还书、条件查询、分页、修改应还日期、删除记录；删除未归还记录时回滚库存并清理罚金。")
bullet("罚金管理：按状态查询、分页、登记缴纳。")
bullet("统计报表：分类借阅量、借阅排行、近 12 个月趋势与基础指标。")
bullet("读者自助注册：中文姓名、身份证校验位、手机号唯一、密码强度、读者档案联动。")
page_break()

# ============================ 2 技术选型与架构 ============================
doc.add_heading("2　技术选型与架构", level=1)
doc.add_heading("2.1　技术栈", level=2)
table(["技术", "版本", "用途"], [
    ["Servlet", "3.1", "请求入口、编码过滤器、会话管理"],
    ["JSP + EL + JSTL", "2.3", "视图渲染，页头页脚复用"],
    ["Spring MVC", "5.3.39", "控制器分发、参数绑定、拦截器、统一异常"],
    ["JDBC + JdbcTemplate", "Spring 5.3", "参数化 SQL、行映射、事务"],
    ["Druid", "1.2.23", "数据库连接池"],
    ["MySQL", "8.0.29", "数据存储，utf8mb4 / InnoDB"],
    ["Tomcat + Maven", "9.0.124 / 3.9", "运行与构建"],
], [4.5, 3.2, 9.2])
doc.add_heading("2.2　分层结构", level=2)
p("Controller 只接收参数、调用业务、返回视图名；Service 承担规则与事务边界；DAO 只写 SQL 与结果集映射。实体与表字段一一对应，JSP 不连接数据库、不拼 SQL。")
code("Controller → Service → DAO → JdbcTemplate → MySQL\n                     ↓\n               PageResult / 实体 → JSP")
doc.add_heading("2.3　请求链路", level=2)
p("以借书为例：浏览器 POST /borrow/save → EncodingFilter 统一 UTF-8 → LoginInterceptor 校验会话 → AdminInterceptor 校验管理员 → BorrowController 取当前经办人 → BorrowService.borrow 开启事务 → 校验图书、读者、额度、罚金 → BorrowDao.insert 与 BookDao.decreaseAvailable → 提交或回滚 → 重定向借阅列表。")
page_break()

# ============================ 3 数据库设计 ============================
doc.add_heading("3　数据库设计", level=1)
doc.add_heading("3.1　设计原则", level=2)
p("库名 library_db，字符集 utf8mb4，存储引擎 InnoDB。表名统一 t_ 前缀、字段小写下划线；每表自增主键 id；业务主键加唯一约束；外键字段与主表主键同名；金额 DECIMAL(10,2)，时间 DATETIME；状态用 TINYINT 并在注释中列出取值；高频字段建索引；密码只存密文。")
doc.add_heading("3.2　实体关系", level=2)
p("系统共 6 张表、6 处物理外键和 1 处逻辑关联。分类与图书 1:N，图书与借阅 1:N，读者与借阅 1:N，用户与借阅 1:N（经办），借阅与罚金 1:N，读者与罚金 1:N；用户与读者通过 reader_id 一对一绑定。")
if os.path.exists(ER):
    par = doc.add_paragraph(); par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.add_run().add_picture(ER, width=Cm(16))
    caption("图 3-1　系统 E-R 图（实体、属性、主键与外键、联系类型）")
doc.add_heading("3.3　表清单", level=2)
table(["表名", "类型", "说明"], [
    ["t_user", "账号表", "登录、角色、实名信息、读者绑定"],
    ["t_reader", "主数据表", "读者档案、类型、额度、状态"],
    ["t_category", "主数据表", "图书分类"],
    ["t_book", "主数据表", "图书典藏、库存"],
    ["t_borrow", "业务明细表", "借阅流水、经办人、状态、罚金"],
    ["t_fine", "业务明细表", "逾期罚金与缴纳状态"],
], [3.5, 3.2, 10.2])
page_break()

# ============================ 4 表结构 ============================
doc.add_heading("4　表结构说明", level=1)
p("以下结构由 information_schema 导出，与 db/library.sql 一致。为节省篇幅，省略每张表共有的 create_time、update_time 两列的重复说明：create_time 非空默认当前时间，update_time 可空并自动更新。")

schema = {}
out = subprocess.check_output([
    MYSQL, "--host=localhost", "--port=3307", "--user=root", "--default-character-set=utf8mb4",
    "-N", "-e",
    "select table_name,column_name,column_type,is_nullable,column_key,ifnull(column_default,''),column_comment "
    "from information_schema.columns where table_schema='library_db' order by table_name,ordinal_position"
], text=True, encoding="utf-8")
for line in out.splitlines():
    parts = line.split("\t")
    if len(parts) >= 7:
        schema.setdefault(parts[0], []).append(parts[1:])

for idx, tname in enumerate(["t_user", "t_reader", "t_category", "t_book", "t_borrow", "t_fine"], 1):
    doc.add_heading(f"4.{idx}　{tname}", level=3)
    rows = []
    for col, typ, nullable, key, default, comment in schema.get(tname, []):
        constraint = "主键" if key == "PRI" else ("唯一" if key == "UNI" else ("索引" if key == "MUL" else ""))
        if nullable == "NO" and key != "PRI":
            constraint = (constraint + "、" if constraint else "") + "非空"
        rows.append([col, typ, "是" if nullable == "YES" else "否", constraint, default or "—", comment or "—"])
    table(["字段", "类型", "可空", "约束", "默认", "说明"], rows, [3.6, 3.2, 1.4, 2.2, 2.0, 5.6], font_size=8.5)
    doc.add_paragraph().paragraph_format.space_after = Pt(2)

page_break()

# ============================ 5 功能实现 ============================
doc.add_heading("5　功能实现", level=1)
doc.add_heading("5.1　登录与权限", level=2)
p("账号密码在服务端校验；登录失败统一提示“账号或密码错误”，不暴露账号是否存在；连续 5 次失败锁定 10 分钟，失败计数使用 REQUIRES_NEW 独立事务，避免随登录事务回滚。登录成功写入 Session，顶部显示姓名与角色。LoginInterceptor 拦截全部业务路径，未登录跳转登录页并提示；AdminInterceptor 拦截图书、读者、分类、报表、借还办理与借阅改删，越权返回 403。")
doc.add_heading("5.2　图书与分类管理", level=2)
p("图书支持书名/作者模糊、分类、状态三个条件与分页；新增修改使用 @Valid 加服务端二次校验；删除前统计借阅记录。分类支持编码/名称模糊、状态两个条件与分页；编码与名称必填、名称唯一；删除前统计分类下图书。两者均为管理员专属。")
doc.add_heading("5.3　读者管理与自助注册", level=2)
p("读者支持姓名/证号模糊、状态两个条件与分页；姓名限 2-16 个中文字符，手机号 11 位且唯一，可借额度按学生 3 册、教师 10 册控制。注册在同一事务内写 t_user、写 t_reader、回写 t_user.reader_id，账号与档案一对一绑定。")
doc.add_heading("5.4　借阅与归还事务", level=2)
p("借书校验图书在架、可借数、读者正常、额度未满、未缴罚金不超过 10 元，成功后新增记录并扣减库存；还书写归还时间、恢复库存、按逾期天数生成罚金。两步写操作在同一 @Transactional 方法内，异常整体回滚。")
code("@Transactional(rollbackFor = Exception.class)\npublic void borrow(Long bookId, Long readerId, Long operatorId) {\n    // 校验图书、读者、额度、罚金 ...\n    borrowDao.insert(borrow);\n    bookDao.decreaseAvailable(bookId);\n}")
doc.add_heading("5.5　借阅修改与删除", level=2)
p("管理员可修改应还日期，服务端校验必须晚于借出时间。删除记录时，未归还记录先恢复库存，再删除关联罚金，最后删除借阅记录；已归还记录不重复恢复库存。整个删除在同一事务内完成。")
doc.add_heading("5.6　罚金与统计", level=2)
p("罚金按状态查询与分页，登记缴纳时写 pay_time 并改状态。报表按分类、图书排行、月份聚合，用于馆藏结构与借阅趋势分析。")
page_break()

# ============================ 6 关键代码 ============================
doc.add_heading("6　关键代码", level=1)
doc.add_heading("6.1　密码加盐哈希", level=2)
code("String salt = PasswordUtil.randomSalt();\nString hash = PasswordUtil.hash(password, salt);\n// SHA-256 迭代 1024 次，库中只存 64 位密文与盐")
doc.add_heading("6.2　登录拦截", level=2)
code("HttpSession session = request.getSession(false);\nUser user = session == null ? null : (User) session.getAttribute(SESSION_USER);\nif (user != null) return true;\nresponse.sendRedirect(request.getContextPath() + \"/login?timeout=1\");\nreturn false;")
doc.add_heading("6.3　借阅分页查询", level=2)
code("String where = buildWhere(keyword, status, readerId, params);\nString sql = BASE_SELECT + where + \" ORDER BY b.borrow_time DESC LIMIT ?, ?\";\nparams.add(offset); params.add(size);\nreturn jdbcTemplate.query(sql, BORROW_MAPPER, params.toArray());")
doc.add_heading("6.4　分类分页", level=2)
code("String sql = \"SELECT c.*, (SELECT COUNT(*) FROM t_book b WHERE b.category_id = c.id) AS book_count \"\n        + \"FROM t_category c \" + where + \" ORDER BY c.code LIMIT ?, ?\";")
doc.add_heading("6.5　统一异常页", level=2)
code("@ExceptionHandler(ServiceException.class)\npublic String business(ServiceException e, Model model) {\n    model.addAttribute(\"message\", e.getMessage());\n    return \"error/business\";\n}")
page_break()

# ============================ 7 界面展示 ============================
doc.add_heading("7　界面展示", level=1)
p("界面统一采用顶栏 + 左侧菜单 + 内容区，菜单按角色显示；卡片、表格、下拉均为半透明液态玻璃，支持深浅主题。以下为实际运行截图。")
picture("00-登录页.png", 14.5, "图 7-1　登录页")
picture("01-首页看板.png", 14.5, "图 7-2　管理员看板")
page_break()
picture("02-图书管理.png", 14.5, "图 7-3　图书管理（条件查询与分页）")
picture("07-办理借书.png", 14.5, "图 7-4　管理员代读者借书")
page_break()
picture("08-读者-我的借阅.png", 14.5, "图 7-5　读者查看本人借阅")
picture("09-读者-所有图书.png", 14.5, "图 7-6　馆藏浏览与借出状态")
page_break()

# ============================ 8 测试记录 ============================
doc.add_heading("8　测试记录", level=1)
p("测试环境：Windows + JDK 11 + Tomcat 9.0.124 + MySQL 8.0.29，浏览器 Edge。以下为代表性用例。")
table(["编号", "用例", "步骤", "预期", "结果"], [
    ["T01", "正确登录", "admin / 123456", "进入看板，顶部显示角色", "通过"],
    ["T02", "错误登录", "admin / 错误密码", "统一提示，不暴露账号", "通过"],
    ["T03", "连续失败锁定", "连续 5 次错误", "锁定 10 分钟", "通过"],
    ["T04", "未登录访问", "直接访问 /book/list", "跳转登录页并提示", "通过"],
    ["T05", "读者越权", "reader001 访问 /book/list", "403", "通过"],
    ["T06", "借书扣库存", "管理员为读者借书", "记录新增，可借减一", "通过"],
    ["T07", "还书加库存", "归还未还记录", "状态已还，库存加一，逾期生成罚金", "通过"],
    ["T08", "读者数据隔离", "reader001 查看借阅", "只看本人记录", "通过"],
    ["T09", "分类两条件分页", "关键词“计算机”+状态", "只返回匹配项并分页", "通过"],
    ["T10", "借阅改期", "修改应还日期", "库中应还时间更新", "通过"],
    ["T11", "删除未还记录", "删除借出记录", "库存回滚，记录与罚金删除", "通过"],
    ["T12", "删除已还记录", "删除已归还记录", "库存不重复增加", "通过"],
    ["T13", "删除有图书的分类", "删除“计算机”", "提示存在图书，拒绝删除", "通过"],
    ["T14", "中文与 XSS 字符", "书名输入中文与尖括号", "正常保存与显示", "通过"],
], [1.5, 3.6, 4.6, 5.0, 1.6], font_size=9)
page_break()

# ============================ 9 问题记录 ============================
doc.add_heading("9　问题记录", level=1)
doc.add_heading("9.1　JSP 中文乱码", level=2)
p("现象：页面标题与表单回显出现乱码。排查：响应头缺少 UTF-8，JSP 未声明 pageEncoding。处理：增加 EncodingFilter 统一请求响应编码，并在每个 JSP 首行加 pageEncoding=\"UTF-8\"。")
doc.add_heading("9.2　Druid wall 拒绝动态条件", level=2)
p("现象：带 WHERE 1 = 1 的条件查询报“select alway true condition not allow”。排查：Druid wall 过滤器对恒真条件有限制。处理：连接池改为 filters=stat，保留参数化查询与统计能力。")
doc.add_heading("9.3　登录失败次数不落库", level=2)
p("现象：连续输错密码从不锁定。排查：失败计数与登录校验在同一事务，抛异常后计数一起回滚。处理：拆出 LoginAttemptService，用 REQUIRES_NEW 独立事务写失败次数与锁定时间。")
doc.add_heading("9.4　窄屏表头竖排", level=2)
p("现象：窗口缩到 600 多像素时 10 列表格被压到每列 45px，表头折成竖排。处理：992px 以下表格改为横向滚动并设 860px 最小宽度，筛选控件弹性换行。")
page_break()

# ============================ 10 部署说明 ============================
doc.add_heading("10　部署说明", level=1)
p("环境：JDK 8 或 11、Tomcat 9、MySQL 8.0、Maven 3.6+。")
p("步骤：① 在 MySQL 执行 db/library.sql 建库建表并导入测试数据；② 修改 src/main/resources/jdbc.properties 的地址、账号、密码；③ mvn clean package；④ 将 target/library-management.war 放入 Tomcat webapps；⑤ 启动 Tomcat，访问 http://localhost:8080/library-management/login。")
p("默认管理员 admin / 123456，演示读者 reader001 / Reader1234，首次登录后应修改密码。数据库备份使用 db/library_backup.sql 通过 source 导入。")
p("便携环境已附带 JDK、Tomcat、MySQL，运行「启动便携版.bat」后访问 8090 端口；首次启动会自动建库并导入脚本。")
page_break()

# ============================ 11 总结 ============================
doc.add_heading("11　总结", level=1)
p("本次实训完整走通了需求分析、数据库设计、编码、联调、部署的交付链路。项目重点不在功能堆叠，而在把请求如何进入控制器、如何经过业务层、如何通过 JDBC 落库讲清楚。实现过程中对参数化 SQL、事务边界、角色越权、密码存储和异常兜底做了针对性处理。")
p("不足与改进：罚金模块目前从属借阅，只提供查询与缴纳；统计维度还较粗；界面在极窄屏下依赖横向滚动。后续可补充罚金独立台账、导出报表、操作审计与更细的响应式布局。")
p("通过这次实训，对分层职责、事务一致性和“先设计再编码”的工作方式有了更具体的认识。")

doc.save(OUT)
print("saved", OUT, os.path.getsize(OUT))
