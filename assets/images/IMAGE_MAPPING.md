# 图片映射表

本文档记录了化妆指南模块中使用的图片资源。

## 📊 图片使用统计

- **图片总数**: 8 张
- **总大小**: 约 88 KB
- **来源**: Unsplash
- **用途**: 文章缩略图

---

## 🗺️ 文章缩略图映射

### Knowledge（知识）类文章 - 4篇

| 文章 ID | 文章标题 | 缩略图 | 被引用次数 |
|---------|----------|--------|------------|
| mk001 | Makeup Knowledge Introduction | article_makeup_knowledge.jpg | 2次 (mk001, ms001) |
| mk002 | Basic Makeup Knowledge | article_basic_makeup.jpg | 2次 (mk002, ms002) |
| mk003 | What to Apply Before Lipstick | article_lipstick.jpg | 1次 |
| mk004 | How to Use Facial Cleanser Correctly | article_facial_cleanser.jpg | 2次 (mk004, ms003) |

### Skills（技巧）类文章 - 4篇

| 文章 ID | 文章标题 | 缩略图 | 被引用次数 |
|---------|----------|--------|------------|
| ms001 | Easy Steps to Beautiful Makeup | article_makeup_knowledge.jpg | 复用 |
| ms002 | Simple Makeup Steps for Girls | article_basic_makeup.jpg | 复用 |
| ms003 | Contouring Techniques | article_facial_cleanser.jpg | 复用 |
| ms004 | Eye Makeup Tips for Different Eye Shapes | article_eyeshadow.jpg | 1次 |

### Experience（经验）类文章 - 3篇

| 文章 ID | 文章标题 | 缩略图 | 被引用次数 |
|---------|----------|--------|------------|
| me001 | Effective Methods for Skin Brightening | article_skincare_timing.jpg | 1次 |
| me002 | Correct Skincare Steps | article_winter_skincare.jpg | 1次 |
| me003 | Beginner Makeup Tips | article_eyelash.jpg | 1次 |

---

## 📁 图片文件清单

| # | 文件名 | 大小 | 用途 |
|---|--------|------|------|
| 1 | article_basic_makeup.jpg | 11KB | 基础化妆知识 (2次引用) |
| 2 | article_eyelash.jpg | 12KB | 睫毛/新手化妆技巧 |
| 3 | article_eyeshadow.jpg | 5.9KB | 眼影/眼妆技巧 |
| 4 | article_facial_cleanser.jpg | 12KB | 洁面护肤 (2次引用) |
| 5 | article_lipstick.jpg | 10KB | 口红技巧 |
| 6 | article_makeup_knowledge.jpg | 7.5KB | 化妆知识 (2次引用) |
| 7 | article_skincare_timing.jpg | 15KB | 护肤时机 |
| 8 | article_winter_skincare.jpg | 15KB | 冬季护肤 |

**总大小**: ~88 KB

---

## ✅ 图片复用策略

为了优化 App 体积，部分文章共享相同的缩略图：

- `article_makeup_knowledge.jpg` → mk001, ms001 (化妆知识相关)
- `article_basic_makeup.jpg` → mk002, ms002 (基础化妆相关)
- `article_facial_cleanser.jpg` → mk004, ms003 (护肤清洁相关)

**优点**:
- ✅ 减少 App 体积
- ✅ 减少下载时间
- ✅ 相似主题使用相似图片更合理

---

## 🗑️ 已删除的图片

以下图片在代码中未被使用，已被删除：

- ❌ `mirror_bg.jpg` (268KB) - 镜子背景（未使用）
- ❌ `mirror_zoom_bg.jpg` (519KB) - 镜子缩放背景（未使用）
- ❌ `comparison_before.jpg` (84KB) - 对比前照片（未使用）
- ❌ `comparison_after.jpg` (33KB) - 对比后照片（未使用）
- ❌ `history_before_sample.jpg` (46KB) - 历史记录前示例（未使用）
- ❌ `history_after_sample.jpg` (19KB) - 历史记录后示例（未使用）
- ❌ `article_makeup_knowledge_header.jpg` (35KB) - 文章大图（未使用）

**节省空间**: ~1004 KB (约 1 MB)

---

## 💡 使用方法

在 Flutter 代码中使用这些图片：

```dart
// 在文章卡片中显示缩略图
Image.asset(
  article.thumbnail,  // 例如: 'assets/images/article_makeup_knowledge.jpg'
  width: 112.w,
  height: 112.h,
  fit: BoxFit.cover,
  errorBuilder: (context, error, stackTrace) {
    // 失败时显示占位图标
    return Container(...);
  },
)
```

---

## 📝 图片版权

所有图片来自 Unsplash (https://unsplash.com/)

**Unsplash License**:
- ✅ 免费用于商业和非商业用途
- ✅ 无需许可即可使用
- ✅ 无需署名（但建议署名）
- ❌ 不能在不添加明显变化的情况下销售或分发图片本身

更多信息: https://unsplash.com/license

---

## 🔄 更新记录

### 2025年12月25日 - 优化清理
- ✅ 删除了 7 张未使用的图片
- ✅ 节省了约 1 MB 空间
- ✅ 保留了 8 张实际使用的文章缩略图
- ✅ 更新了映射文档

### 2025年12月25日 - 初始集成
- ✅ 从 Unsplash 下载了 15 张图片
- ✅ 集成到化妆指南模块
- ✅ 更新了数据库配置

---

**最后更新**: 2025年12月25日  
**维护者**: ClarityView 开发团队

