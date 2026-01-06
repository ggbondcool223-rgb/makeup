import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite/utils/utils.dart' as sqflite_utils;
import 'db_clarity_view_entity.dart';

class ClarityViewDatabase {
  static final ClarityViewDatabase _instance = ClarityViewDatabase._internal();
  static Database? _database;

  factory ClarityViewDatabase() {
    return _instance;
  }

  ClarityViewDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'clarityview.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE makeup_articles (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        thumbnail TEXT NOT NULL,
        content TEXT NOT NULL,
        images TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE makeup_comparisons (
        id TEXT PRIMARY KEY,
        before_image_path TEXT NOT NULL,
        after_image_path TEXT,
        thumbnail_path TEXT,
        created_at INTEGER NOT NULL,
        note TEXT,
        tags TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE makeup_usage_records (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        duration_seconds INTEGER NOT NULL,
        start_time INTEGER NOT NULL,
        end_time INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE comparison_usage_relation (
        comparison_id TEXT NOT NULL,
        usage_record_id TEXT NOT NULL,
        PRIMARY KEY (comparison_id, usage_record_id),
        FOREIGN KEY (comparison_id) REFERENCES makeup_comparisons(id) ON DELETE CASCADE,
        FOREIGN KEY (usage_record_id) REFERENCES makeup_usage_records(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE timer_presets (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        total_minutes INTEGER NOT NULL,
        steps TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_articles_category ON makeup_articles(category)',
    );
    await db.execute(
      'CREATE INDEX idx_comparisons_created_at ON makeup_comparisons(created_at)',
    );
    await db.execute(
      'CREATE INDEX idx_usage_records_date ON makeup_usage_records(date)',
    );
    await db.execute(
      'CREATE INDEX idx_timer_presets_type ON timer_presets(type)',
    );

    await _insertInitialData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {}

  Future<void> _insertInitialData(Database db) async {
    await _insertDefaultTimerPresets(db);
    await _insertDefaultArticles(db);
  }

  Future<void> _insertDefaultTimerPresets(Database db) async {
    final quickPreset = TimerPreset(
      id: 'preset_quick',
      name: 'Quick Makeup',
      type: 'quick',
      totalMinutes: 5,
      steps: [
        TimerStep(name: 'Prep & Prime', durationSeconds: 60),
        TimerStep(name: 'Base (Foundation + Concealer)', durationSeconds: 120),
        TimerStep(name: 'Eyes & Brows', durationSeconds: 90),
        TimerStep(name: 'Lips & Blush', durationSeconds: 30),
      ],
    );
    await db.insert('timer_presets', quickPreset.toMap());

    final dailyPreset = TimerPreset(
      id: 'preset_daily',
      name: 'Daily Makeup',
      type: 'daily',
      totalMinutes: 15,
      steps: [
        TimerStep(name: 'Skincare & Primer', durationSeconds: 180),
        TimerStep(name: 'Base (Foundation + Concealer)', durationSeconds: 240),
        TimerStep(name: 'Eyebrows', durationSeconds: 120),
        TimerStep(name: 'Eye Makeup', durationSeconds: 240),
        TimerStep(name: 'Blush & Highlight', durationSeconds: 60),
        TimerStep(name: 'Lips', durationSeconds: 60),
      ],
    );
    await db.insert('timer_presets', dailyPreset.toMap());

    final fullPreset = TimerPreset(
      id: 'preset_full',
      name: 'Full Makeup',
      type: 'full',
      totalMinutes: 30,
      steps: [
        TimerStep(name: 'Skincare', durationSeconds: 300),
        TimerStep(name: 'Primer', durationSeconds: 120),
        TimerStep(name: 'Foundation', durationSeconds: 300),
        TimerStep(name: 'Concealer', durationSeconds: 180),
        TimerStep(name: 'Powder & Contour', durationSeconds: 240),
        TimerStep(name: 'Eyebrows', durationSeconds: 180),
        TimerStep(name: 'Eye Makeup', durationSeconds: 300),
        TimerStep(name: 'Mascara', durationSeconds: 60),
        TimerStep(name: 'Blush & Highlight', durationSeconds: 60),
        TimerStep(name: 'Lips', durationSeconds: 60),
      ],
    );
    await db.insert('timer_presets', fullPreset.toMap());
  }

  Future<void> _insertDefaultArticles(Database db) async {
    final List<MakeupArticle> articles = [
      MakeupArticle(
        id: 'mk001',
        title: 'Makeup Knowledge Introduction',
        category: MakeupCategory.knowledge,
        thumbnail: 'assets/images/article_makeup_knowledge.jpg',
        content: '''# Makeup Knowledge Introduction

Makeup is an art form that enhances natural beauty and boosts confidence. Whether you're a complete beginner or looking to refine your skills, understanding the basics is essential.

## What is Makeup?

Makeup refers to cosmetic products applied to the face and body to enhance appearance. It includes foundations, concealers, eyeshadows, lipsticks, and more.

## Why Learn Makeup?

- Enhances natural features
- Boosts self-confidence
- Allows creative expression
- Professional and social benefits

## Basic Makeup Products

1. **Foundation**: Creates an even skin tone
2. **Concealer**: Covers blemishes and dark circles
3. **Powder**: Sets makeup and controls shine
4. **Blush**: Adds color to cheeks
5. **Eyeshadow**: Enhances eyes
6. **Mascara**: Lengthens and volumizes lashes
7. **Lipstick**: Adds color to lips

## Getting Started

Start with basic products and gradually build your collection. Practice regularly and don't be afraid to experiment!''',
      ),
      MakeupArticle(
        id: 'mk002',
        title: 'Basic Makeup Knowledge',
        category: MakeupCategory.knowledge,
        thumbnail: 'assets/images/article_basic_makeup.jpg',
        content: '''# Basic Makeup Knowledge

Understanding fundamental makeup principles will help you create flawless looks every time.

## Skin Preparation

Always start with clean, moisturized skin. Use a primer to create a smooth base for makeup application.

## Foundation Selection

Choose a foundation that matches your skin tone and type:
- Oily skin: Matte or oil-free formulas
- Dry skin: Hydrating or dewy formulas
- Combination skin: Balanced formulas

## Color Theory

Understanding color is crucial:
- Warm tones: Yellow or golden undertones
- Cool tones: Pink or blue undertones
- Neutral tones: Balanced undertones

## Tools and Brushes

Invest in quality tools:
- Foundation brush or sponge
- Powder brush
- Eyeshadow brushes (various sizes)
- Blush brush
- Lip brush

## Application Order

1. Primer
2. Foundation
3. Concealer
4. Powder
5. Eyebrows
6. Eyeshadow
7. Eyeliner
8. Mascara
9. Blush
10. Lipstick''',
      ),
      MakeupArticle(
        id: 'mk003',
        title: 'What to Apply Before Lipstick',
        category: MakeupCategory.knowledge,
        thumbnail: 'assets/images/article_lipstick.jpg',
        content: '''# What to Apply Before Lipstick

Proper lip preparation ensures long-lasting, beautiful lip color.

## Step 1: Exfoliate

Remove dead skin cells with a gentle lip scrub. This creates a smooth canvas for lipstick application.

## Step 2: Moisturize

Apply a hydrating lip balm and let it absorb for a few minutes. This prevents lipstick from looking dry or cracked.

## Step 3: Lip Primer (Optional)

A lip primer helps lipstick last longer and prevents feathering. Apply a thin layer and let it set.

## Step 4: Lip Liner

Outline your lips with a lip liner that matches your lipstick. This defines the shape and prevents color from bleeding.

## Step 5: Concealer (Optional)

For more defined lips, apply concealer around the lip line to clean up edges and make the color pop.

## Pro Tips

- Blot lips gently before applying lipstick
- For matte lipsticks, skip heavy balm
- Always remove lip products before bed''',
      ),
      MakeupArticle(
        id: 'mk004',
        title: 'How to Use Facial Cleanser Correctly',
        category: MakeupCategory.knowledge,
        thumbnail: 'assets/images/article_facial_cleanser.jpg',
        content: '''# How to Use Facial Cleanser Correctly

Proper cleansing is the foundation of healthy skin and successful makeup application.

## Why Cleanse?

Cleansing removes:
- Makeup residue
- Dirt and pollution
- Excess oil
- Dead skin cells

## Step-by-Step Guide

### Step 1: Remove Makeup First

Use a makeup remover or cleansing oil for heavy makeup, especially around eyes.

### Step 2: Wet Your Face

Use lukewarm water. Hot water can strip natural oils; cold water doesn't clean effectively.

### Step 3: Apply Cleanser

- Use a dime-sized amount
- Warm it between your palms
- Apply in circular motions

### Step 4: Massage Gently

- Spend 30-60 seconds massaging
- Focus on oily areas (T-zone)
- Be gentle around eyes

### Step 5: Rinse Thoroughly

Ensure all cleanser is removed. Residue can clog pores and cause breakouts.

### Step 6: Pat Dry

Use a clean towel and pat (don't rub) your face dry.

## Frequency

- Morning: Light cleanse
- Evening: Double cleanse if wearing makeup
- Avoid over-cleansing (can damage skin barrier)''',
      ),
      MakeupArticle(
        id: 'ms001',
        title: 'Easy Steps to Beautiful Makeup',
        category: MakeupCategory.skills,
        thumbnail: 'assets/images/article_makeup_knowledge.jpg',
        content: '''# Easy Steps to Beautiful Makeup

Create a stunning look in just a few simple steps!

## Quick Everyday Makeup Routine

### Step 1: Perfect Base (5 minutes)

1. Apply primer
2. Blend foundation with a sponge
3. Conceal under eyes and blemishes
4. Set with translucent powder

### Step 2: Define Features (3 minutes)

1. Fill in eyebrows with light strokes
2. Apply neutral eyeshadow
3. Add a touch of blush to cheeks

### Step 3: Highlight Eyes (3 minutes)

1. Curl lashes
2. Apply mascara (2 coats)
3. Optional: Add eyeliner for definition

### Step 4: Finish the Look (2 minutes)

1. Apply lip balm or nude lipstick
2. Set with setting spray (optional)

## Time-Saving Tips

- Use multi-purpose products (lip and cheek tint)
- Master the "no-makeup" makeup look
- Prep skin the night before
- Organize makeup for easy access

## Common Mistakes to Avoid

- Skipping primer
- Wrong foundation shade
- Over-powdering
- Neglecting to blend''',
      ),
      MakeupArticle(
        id: 'ms002',
        title: 'Simple Makeup Steps for Girls',
        category: MakeupCategory.skills,
        thumbnail: 'assets/images/article_basic_makeup.jpg',
        content: '''# Simple Makeup Steps for Girls

A beginner-friendly guide to natural, fresh makeup.

## Natural Everyday Look

### Skin (Fresh & Glowing)

1. **Moisturize**: Hydrate skin thoroughly
2. **Primer**: Apply pore-minimizing primer
3. **Foundation**: Use light to medium coverage
4. **Concealer**: Brighten under eyes
5. **Powder**: Set only where needed

### Eyes (Bright & Awake)

1. **Eyebrows**: Fill gaps naturally
2. **Eyeshadow**: Use neutral tones
3. **Eyeliner**: Tight-line for subtle definition
4. **Mascara**: Focus on upper lashes

### Cheeks (Healthy Flush)

1. **Blush**: Apply to apples of cheeks
2. **Highlighter**: Dab on cheekbones

### Lips (Soft & Pretty)

1. **Lip balm**: Hydrate first
2. **Lip tint or gloss**: Natural pink or coral

## Product Recommendations

- Lightweight BB cream instead of heavy foundation
- Cream products for natural finish
- Neutral eyeshadow palette
- Tinted lip balm for easy application

## Quick Tips

- Less is more for daily makeup
- Blend everything well
- Choose one feature to emphasize
- Practice makes perfect''',
      ),
      MakeupArticle(
        id: 'ms003',
        title: 'Contouring Techniques',
        category: MakeupCategory.skills,
        thumbnail: 'assets/images/article_facial_cleanser.jpg',
        content: '''# Contouring Techniques

Learn to sculpt and define your facial features with contouring.

## What is Contouring?

Contouring uses darker shades to create shadows and lighter shades (highlighting) to bring features forward.

## Basic Contouring Map

### Where to Contour:
- Hollows of cheeks
- Sides of nose
- Jawline
- Hairline
- Sides of forehead

### Where to Highlight:
- Center of forehead
- Bridge of nose
- Under eyes (triangle shape)
- Cupid's bow
- Chin
- Cheekbones

## Step-by-Step Guide

### Step 1: Choose Your Products
- Cream or powder contour (2 shades darker)
- Highlighter (lighter than skin tone)
- Blending tools (brush or sponge)

### Step 2: Apply Contour
Apply contour in the "3" shape:
- Start at forehead
- Down cheekbone
- Along jawline

### Step 3: Apply Highlighter
Create inverted triangle under eyes and highlight other key areas.

### Step 4: Blend, Blend, Blend!
Use circular motions to blend seamlessly. No harsh lines!

## Pro Tips
- Start with less product
- Natural lighting for best results
- Cream products for dry skin
- Powder for oily skin
- Set with translucent powder''',
      ),
      MakeupArticle(
        id: 'ms004',
        title: 'Eye Makeup Tips for Different Eye Shapes',
        category: MakeupCategory.skills,
        thumbnail: 'assets/images/article_eyeshadow.jpg',
        content: '''# Eye Makeup Tips for Different Eye Shapes

Enhance your natural eye shape with these customized techniques.

## Identifying Your Eye Shape

Look in the mirror and determine which category fits:
- Almond eyes
- Round eyes
- Hooded eyes
- Monolid eyes
- Downturned eyes
- Upturned eyes

## Almond Eyes

**Characteristics**: Balanced proportions, visible crease

**Makeup Tips**:
- You can wear any style!
- Try winged eyeliner
- Smokey eye looks great
- Apply mascara evenly

## Round Eyes

**Characteristics**: Large, prominent, circular shape

**Makeup Tips**:
- Create elongation with liner
- Dark colors on outer corners
- Avoid dark colors on lower lash line
- Cat-eye liner works well

## Hooded Eyes

**Characteristics**: Skin fold covers crease

**Makeup Tips**:
- Apply shadow above the crease
- Winged liner works best
- Avoid thick liner on lid
- Highlight brow bone

## Monolid Eyes

**Characteristics**: No visible crease

**Makeup Tips**:
- Gradient eyeshadow technique
- Thin eyeliner close to lashes
- Focus mascara on outer lashes
- Create "false crease" with shadow

## Downturned Eyes

**Characteristics**: Outer corners point downward

**Makeup Tips**:
- Lift outer corners with liner
- Focus highlight on inner corners
- Apply mascara on outer lashes
- Avoid dark colors on outer lower lash

## Upturned Eyes

**Characteristics**: Outer corners point upward

**Makeup Tips**:
- Balance with liner on lower lash line
- Smokey eye suits this shape
- Apply darker shades to outer corners''',
      ),
      MakeupArticle(
        id: 'me001',
        title: 'Effective Methods for Skin Brightening',
        category: MakeupCategory.experience,
        thumbnail: 'assets/images/article_skincare_timing.jpg',
        content: '''# Effective Methods for Skin Brightening

Safe and effective approaches to achieving radiant, even-toned skin.

## Understanding Skin Brightening

Skin brightening focuses on:
- Evening out skin tone
- Reducing dark spots
- Enhancing natural radiance
- Protecting from sun damage

## Skincare Routine for Brighter Skin

### Morning Routine

1. **Gentle Cleanser**: Remove overnight oils
2. **Vitamin C Serum**: Brightens and protects
3. **Moisturizer**: Hydrate skin
4. **Sunscreen SPF 50+**: Essential for preventing darkening

### Evening Routine

1. **Double Cleanse**: Remove makeup and impurities
2. **Exfoliate** (2-3 times weekly): Remove dead cells
3. **Treatment Serum**: Niacinamide or alpha arbutin
4. **Night Cream**: Repair and nourish

## Key Ingredients

- **Vitamin C**: Brightens and evens tone
- **Niacinamide**: Reduces dark spots
- **Alpha Arbutin**: Lightens pigmentation
- **Kojic Acid**: Natural brightener
- **Licorice Extract**: Soothes and brightens

## Lifestyle Tips

- Drink 8 glasses of water daily
- Eat antioxidant-rich foods
- Get 7-8 hours of sleep
- Manage stress levels
- Exercise regularly

## Professional Treatments

- Chemical peels
- Laser treatments
- Microdermabrasion
- Vitamin C facials

## Important Notes

- Results take 4-6 weeks minimum
- Consistency is key
- Always patch test new products
- Consult dermatologist for stubborn issues''',
      ),
      MakeupArticle(
        id: 'me002',
        title: 'Correct Skincare Steps',
        category: MakeupCategory.experience,
        thumbnail: 'assets/images/article_winter_skincare.jpg',
        content: '''# Correct Skincare Steps

The ultimate guide to layering skincare products for maximum effectiveness.

## The Golden Rule

Apply products from thinnest to thickest consistency.

## Complete Skincare Routine

### Morning Routine (7 Steps)

1. **Cleanser** (1 min)
   - Remove overnight oils and sweat
   - Use gentle, pH-balanced cleanser

2. **Toner** (30 sec)
   - Balance skin pH
   - Prep skin for absorption

3. **Essence** (30 sec)
   - Hydrate and nourish
   - Pat gently into skin

4. **Serum** (1 min)
   - Target specific concerns
   - Vitamin C for morning

5. **Eye Cream** (30 sec)
   - Gentle patting motion
   - Focus on dark circles and fine lines

6. **Moisturizer** (1 min)
   - Lock in hydration
   - Choose based on skin type

7. **Sunscreen** (1 min)
   - SPF 30-50
   - Reapply every 2 hours

### Evening Routine (8-10 Steps)

1. **Makeup Remover/Oil Cleanser**
   - First cleanse for makeup removal

2. **Water-based Cleanser**
   - Second cleanse for deep cleaning

3. **Exfoliator** (2-3x weekly)
   - Remove dead skin cells
   - Chemical or physical exfoliant

4. **Toner**
   - Restore pH balance

5. **Essence**
   - Deep hydration

6. **Treatment/Serum**
   - Retinol, niacinamide, or other actives

7. **Sheet Mask** (1-2x weekly)
   - Extra hydration and nutrients

8. **Eye Cream**
   - Prevent aging signs

9. **Moisturizer**
   - Night cream for repair

10. **Face Oil/Sleeping Mask** (optional)
    - Extra nourishment

## Wait Times Between Products

- Toner to essence: 30 seconds
- Serum to moisturizer: 1-2 minutes
- Moisturizer to sunscreen: 2-3 minutes

## Common Mistakes

- ❌ Skipping sunscreen
- ❌ Over-exfoliating
- ❌ Using too many actives at once
- ❌ Not removing makeup properly
- ❌ Applying products in wrong order''',
      ),
      MakeupArticle(
        id: 'me003',
        title: 'Beginner Makeup Tips',
        category: MakeupCategory.experience,
        thumbnail: 'assets/images/article_eyelash.jpg',
        content: '''# Beginner Makeup Tips

Essential advice for those just starting their makeup journey.

## Getting Started

### Build Your Starter Kit

**Essential Products** (Start with these 10):
1. Moisturizer with SPF
2. Tinted moisturizer or BB cream
3. Concealer
4. Setting powder
5. Eyebrow pencil
6. Neutral eyeshadow palette
7. Mascara
8. Blush
9. Lip gloss or tinted balm
10. Makeup remover

**Basic Tools**:
- Beauty sponge or foundation brush
- Powder brush
- Small eyeshadow brush
- Spoolie for brows

## Common Beginner Mistakes

### 1. Wrong Foundation Shade
**Solution**: Test on jawline in natural light

### 2. Cakey Makeup
**Solution**: Use less product and build gradually

### 3. Harsh Eyebrows
**Solution**: Use light, feathery strokes

### 4. Raccoon Eyes
**Solution**: Set eyeliner with eyeshadow

### 5. Unblended Makeup
**Solution**: Always blend edges well

## Practice Techniques

### Week 1: Skin
- Perfect your base
- Practice blending foundation
- Learn to conceal properly

### Week 2: Eyes
- Master mascara application
- Try simple eyeshadow looks
- Practice eyeliner

### Week 3: Face
- Learn to apply blush correctly
- Try contouring basics
- Experiment with highlighter

### Week 4: Lips
- Practice lip liner
- Try different lip colors
- Perfect your application

## Pro Tips from Experience

1. **Natural lighting is essential** - Apply makeup near a window
2. **Less is more** - Start with small amounts
3. **Invest in good brushes** - They make a huge difference
4. **Practice regularly** - 15 minutes daily
5. **Watch tutorials** - Learn from experts
6. **Don't compare** - Everyone's journey is different
7. **Have fun** - Makeup should be enjoyable!

## Quick Daily Routine (10 minutes)

1. Moisturizer (1 min)
2. Tinted moisturizer (2 min)
3. Concealer under eyes (1 min)
4. Fill in brows (2 min)
5. Mascara (2 min)
6. Lip gloss (1 min)
7. Blush (1 min)

## When to Upgrade

After 3-6 months, consider adding:
- Primer
- Full coverage foundation
- Eyeliner
- More eyeshadow colors
- Lipsticks in various shades
- Contouring products
- Setting spray''',
      ),
    ];

    for (var article in articles) {
      await db.insert('makeup_articles', article.toMap());
    }
  }

  Future<List<MakeupArticle>> getAllArticles() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('makeup_articles');
    return maps.map((map) => MakeupArticle.fromMap(map)).toList();
  }

  Future<List<MakeupArticle>> getArticlesByCategory(
    MakeupCategory category,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'makeup_articles',
      where: 'category = ?',
      whereArgs: [category.name],
    );
    return maps.map((map) => MakeupArticle.fromMap(map)).toList();
  }

  Future<MakeupArticle?> getArticleById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'makeup_articles',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return MakeupArticle.fromMap(maps.first);
  }

  Future<int> insertComparison(MakeupComparison comparison) async {
    final db = await database;
    return await db.insert('makeup_comparisons', comparison.toMap());
  }

  Future<int> updateComparison(MakeupComparison comparison) async {
    final db = await database;
    return await db.update(
      'makeup_comparisons',
      comparison.toMap(),
      where: 'id = ?',
      whereArgs: [comparison.id],
    );
  }

  Future<int> deleteComparison(String id) async {
    final db = await database;
    return await db.delete(
      'makeup_comparisons',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<MakeupComparison>> getAllComparisons() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'makeup_comparisons',
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => MakeupComparison.fromMap(map)).toList();
  }

  Future<List<MakeupComparison>> getComparisonsByDate(DateTime date) async {
    final db = await database;
    final startTimestamp =
        DateTime(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        1000;
    final endTimestamp =
        DateTime(
          date.year,
          date.month,
          date.day,
          23,
          59,
          59,
        ).millisecondsSinceEpoch ~/
        1000;

    final List<Map<String, dynamic>> maps = await db.query(
      'makeup_comparisons',
      where: 'created_at >= ? AND created_at <= ?',
      whereArgs: [startTimestamp, endTimestamp],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => MakeupComparison.fromMap(map)).toList();
  }

  Future<int> getTotalComparisonCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM makeup_comparisons',
    );
    return sqflite_utils.firstIntValue(result) ?? 0;
  }

  Future<int> insertUsageRecord(MakeupUsageRecord record) async {
    final db = await database;
    return await db.insert('makeup_usage_records', record.toMap());
  }

  Future<int> updateUsageRecord(MakeupUsageRecord record) async {
    final db = await database;
    return await db.update(
      'makeup_usage_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteUsageRecord(String id) async {
    final db = await database;
    return await db.delete(
      'makeup_usage_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<MakeupUsageRecord?> getUsageRecordByDate(DateTime date) async {
    final db = await database;
    final dateStr =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final List<Map<String, dynamic>> maps = await db.query(
      'makeup_usage_records',
      where: 'date = ?',
      whereArgs: [dateStr],
    );
    if (maps.isEmpty) return null;
    return MakeupUsageRecord.fromMap(maps.first);
  }

  Future<List<MakeupUsageRecord>> getUsageRecordsByMonth(
    int year,
    int month,
  ) async {
    final db = await database;
    final monthStr = '$year-${month.toString().padLeft(2, '0')}';
    final List<Map<String, dynamic>> maps = await db.query(
      'makeup_usage_records',
      where: 'date LIKE ?',
      whereArgs: ['$monthStr%'],
      orderBy: 'date ASC',
    );
    return maps.map((map) => MakeupUsageRecord.fromMap(map)).toList();
  }

  Future<int> getMonthlyUsageDays(int year, int month) async {
    final db = await database;
    final monthStr = '$year-${month.toString().padLeft(2, '0')}';
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM makeup_usage_records WHERE date LIKE ?',
      ['$monthStr%'],
    );
    return sqflite_utils.firstIntValue(result) ?? 0;
  }

  Future<int> getStreakDays() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'makeup_usage_records',
      orderBy: 'date DESC',
    );

    if (maps.isEmpty) return 0;

    int streak = 0;
    DateTime? lastDate;

    for (var map in maps) {
      DateTime currentDate = DateTime.parse(map['date']);

      if (lastDate == null) {
        final today = DateTime.now();
        final yesterday = today.subtract(const Duration(days: 1));

        if (_isSameDate(currentDate, today) ||
            _isSameDate(currentDate, yesterday)) {
          streak = 1;
          lastDate = currentDate;
        } else {
          break;
        }
      } else {
        final expectedDate = lastDate.subtract(const Duration(days: 1));
        if (_isSameDate(currentDate, expectedDate)) {
          streak++;
          lastDate = currentDate;
        } else {
          break;
        }
      }
    }

    return streak;
  }

  bool _isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  Future<int> linkComparisonToUsageRecord(
    String comparisonId,
    String usageRecordId,
  ) async {
    final db = await database;
    return await db.insert('comparison_usage_relation', {
      'comparison_id': comparisonId,
      'usage_record_id': usageRecordId,
    });
  }

  Future<List<MakeupComparison>> getComparisonsByUsageRecordId(
    String usageRecordId,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
      SELECT c.* FROM makeup_comparisons c
      INNER JOIN comparison_usage_relation r ON c.id = r.comparison_id
      WHERE r.usage_record_id = ?
      ORDER BY c.created_at DESC
    ''',
      [usageRecordId],
    );
    return maps.map((map) => MakeupComparison.fromMap(map)).toList();
  }

  Future<List<TimerPreset>> getAllTimerPresets() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('timer_presets');
    return maps.map((map) => TimerPreset.fromMap(map)).toList();
  }

  Future<TimerPreset?> getTimerPresetByType(String type) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'timer_presets',
      where: 'type = ?',
      whereArgs: [type],
    );
    if (maps.isEmpty) return null;
    return TimerPreset.fromMap(maps.first);
  }

  Future<int> insertTimerPreset(TimerPreset preset) async {
    final db = await database;
    return await db.insert('timer_presets', preset.toMap());
  }

  Future<int> deleteTimerPreset(String id) async {
    final db = await database;
    return await db.delete('timer_presets', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('makeup_comparisons');
    await db.delete('makeup_usage_records');
    await db.delete('comparison_usage_relation');
  }
}
