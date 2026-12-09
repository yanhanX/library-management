# -*- coding: utf-8 -*-
"""生成图书管理系统 E-R 图，输出 PNG。"""
from PIL import Image, ImageDraw, ImageFont

W, H = 1800, 1180
img = Image.new("RGB", (W, H), (248, 250, 255))
d = ImageDraw.Draw(img)
font_title = ImageFont.truetype(r"C:\Windows\Fonts\msyh.ttc", 42)
font_ent = ImageFont.truetype(r"C:\Windows\Fonts\msyh.ttc", 26)
font_field = ImageFont.truetype(r"C:\Windows\Fonts\msyh.ttc", 21)
font_rel = ImageFont.truetype(r"C:\Windows\Fonts\msyh.ttc", 20)

# 标题
d.text((60, 30), "图书管理系统 E-R 图", font=font_title, fill=(31, 45, 90))

entities = {
    "t_user": (70, 150, ["id (PK)", "username", "password", "real_name", "role", "reader_id (FK)"]),
    "t_reader": (70, 620, ["id (PK)", "reader_no", "name", "gender", "phone", "max_borrow", "status"]),
    "t_category": (660, 150, ["id (PK)", "code", "name", "description", "status"]),
    "t_book": (660, 470, ["id (PK)", "book_no", "title", "author", "category_id (FK)", "total_count", "available_count"]),
    "t_borrow": (1210, 430, ["id (PK)", "book_id (FK)", "reader_id (FK)", "operator_id (FK)", "borrow_time", "due_time", "status", "fine_amount"]),
    "t_fine": (1210, 850, ["id (PK)", "borrow_id (FK)", "reader_id (FK)", "amount", "status", "pay_time"]),
}

box_w, line_h, head_h = 360, 34, 48
boxes = {}
for name, (x, y, fields) in entities.items():
    h = head_h + line_h * len(fields) + 14
    boxes[name] = (x, y, x + box_w, y + h)
    d.rounded_rectangle((x, y, x + box_w, y + h), radius=16, fill=(255, 255, 255),
                        outline=(79, 110, 247), width=3)
    d.rounded_rectangle((x, y, x + box_w, y + head_h), radius=16, fill=(79, 110, 247))
    d.rectangle((x, y + head_h - 16, x + box_w, y + head_h), fill=(79, 110, 247))
    tw = d.textlength(name, font=font_ent)
    d.text((x + (box_w - tw) / 2, y + 8), name, font=font_ent, fill=(255, 255, 255))
    for i, f in enumerate(fields):
        color = (180, 40, 60) if "(PK)" in f else ((20, 120, 80) if "(FK)" in f else (45, 55, 75))
        d.text((x + 18, y + head_h + 8 + i * line_h), f, font=font_field, fill=color)

def center(name, side):
    x1, y1, x2, y2 = boxes[name]
    if side == "left":
        return x1, (y1 + y2) / 2
    if side == "right":
        return x2, (y1 + y2) / 2
    if side == "top":
        return (x1 + x2) / 2, y1
    return (x1 + x2) / 2, y2

def rel(p1, p2, label, lpos):
    d.line([p1, p2], fill=(90, 105, 140), width=3)
    d.ellipse((p1[0] - 5, p1[1] - 5, p1[0] + 5, p1[1] + 5), fill=(79, 110, 247))
    d.ellipse((p2[0] - 5, p2[1] - 5, p2[0] + 5, p2[1] + 5), fill=(79, 110, 247))
    d.text(lpos, label, font=font_rel, fill=(31, 45, 90))

# 分类 1:N 图书
rel((boxes["t_category"][0] + 80, boxes["t_category"][3]), (boxes["t_book"][0] + 80, boxes["t_book"][1]), "1 : N  分类包含图书", (735, 300))
# 图书 1:N 借阅
rel((boxes["t_book"][2], boxes["t_book"][1] + 150), (boxes["t_borrow"][0], boxes["t_borrow"][1] + 150), "1 : N  图书被借阅", (1060, 600))
# 读者 1:N 借阅
rel((boxes["t_reader"][2], boxes["t_reader"][1] + 100), (boxes["t_borrow"][0] + 60, boxes["t_borrow"][3]), "1 : N  读者借阅", (760, 800))
# 用户 1:N 借阅（经办）
rel((boxes["t_user"][2], boxes["t_user"][1] + 80), (boxes["t_borrow"][0] + 200, boxes["t_borrow"][1]), "1 : N  管理员经办", (900, 245))
# 借阅 1:N 罚金
rel((boxes["t_borrow"][0] + 200, boxes["t_borrow"][3]), (boxes["t_fine"][0] + 200, boxes["t_fine"][1]), "1 : N  逾期产生罚金", (1180, 750))
# 读者 1:N 罚金
rel((boxes["t_reader"][2], boxes["t_reader"][3] - 80), (boxes["t_fine"][0], boxes["t_fine"][1] + 80), "1 : N  读者承担罚金", (700, 930))
# 用户 1:1 读者（逻辑关联）
d.line([(boxes["t_user"][0] + 40, boxes["t_user"][3]), (boxes["t_reader"][0] + 40, boxes["t_reader"][1])],
       fill=(140, 110, 200), width=3)
d.text((110, 500), "1 : 1  账号绑定读者档案", font=font_rel, fill=(110, 80, 170))

# 图例
d.rounded_rectangle((70, 1060, 1680, 1140), radius=12, fill=(255, 255, 255), outline=(200, 210, 230), width=2)
d.text((90, 1075), "说明：PK 主键，FK 外键；物理外键 6 处，t_user.reader_id 为逻辑关联；所有表均含 create_time。",
       font=font_rel, fill=(70, 80, 100))

img.save(r"C:\Users\Administrator\Documents\deepseek-harness\default-workspace\library-management\docs\E-R图.png")
print("saved")
