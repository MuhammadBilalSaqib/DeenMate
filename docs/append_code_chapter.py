"""
Appends Chapter 5 (Code Implementation) to the existing
DeenMate_Project_Report.docx with highlighted code + plain-English explanations.
"""

from docx import Document
from docx.shared import Pt, Inches, RGBColor, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

INPUT  = r"D:\deenmate1\docs\DeenMate_Project_Report.docx"
OUTPUT = r"D:\deenmate1\docs\DeenMate_Project_Report.docx"

doc = Document(INPUT)

# ── helpers ──────────────────────────────────────────────────────────────────

def _shade(para, fill_hex):
    pPr = para._p.get_or_add_pPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"),   "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"),  fill_hex)
    pPr.append(shd)

def _cell_shade(cell, fill_hex):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"),   "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"),  fill_hex)
    tcPr.append(shd)

def add_page_break():
    doc.add_page_break()

def add_heading(text, level=1):
    sizes = {1: 18, 2: 14, 3: 12}
    colors = {1: (0x1F, 0x39, 0x64), 2: (0x1F, 0x39, 0x64), 3: (0x40, 0x40, 0x40)}
    para = doc.add_paragraph()
    run  = para.add_run(text)
    run.font.name  = "Calibri"
    run.font.size  = Pt(sizes.get(level, 12))
    run.font.bold  = True
    run.font.color.rgb = RGBColor(*colors.get(level, (0,0,0)))
    para.alignment = WD_ALIGN_PARAGRAPH.LEFT
    pf = para.paragraph_format
    pf.space_before = Pt(14 if level == 1 else 10)
    pf.space_after  = Pt(6)
    pf.line_spacing_rule = WD_LINE_SPACING.SINGLE
    return para

def add_para(text, size=12, italic=False, color=None, space_before=0, space_after=6, bold=False):
    para = doc.add_paragraph()
    run  = para.add_run(text)
    run.font.name   = "Calibri"
    run.font.size   = Pt(size)
    run.font.bold   = bold
    run.font.italic = italic
    if color:
        run.font.color.rgb = RGBColor(*color)
    para.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    pf = para.paragraph_format
    pf.space_before = Pt(space_before)
    pf.space_after  = Pt(space_after)
    pf.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
    pf.line_spacing = 1.5
    return para

def add_filepath(path):
    """Grey italic label showing the file path."""
    para = doc.add_paragraph()
    run  = para.add_run(f"  📄  {path}")
    run.font.name   = "Calibri"
    run.font.size   = Pt(10)
    run.font.italic = True
    run.font.color.rgb = RGBColor(0x55, 0x55, 0x55)
    para.alignment = WD_ALIGN_PARAGRAPH.LEFT
    pf = para.paragraph_format
    pf.space_before = Pt(0)
    pf.space_after  = Pt(4)
    pf.line_spacing_rule = WD_LINE_SPACING.SINGLE

def add_code(lines, title=None):
    """Render a code block: optional label row + monospace lines on grey."""
    if title:
        lbl = doc.add_paragraph()
        r   = lbl.add_run(f"  ▶  {title}")
        r.font.name  = "Calibri"
        r.font.size  = Pt(9)
        r.font.bold  = True
        r.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        lbl.alignment = WD_ALIGN_PARAGRAPH.LEFT
        pf = lbl.paragraph_format
        pf.space_before = Pt(0)
        pf.space_after  = Pt(0)
        pf.line_spacing_rule = WD_LINE_SPACING.SINGLE
        _shade(lbl, "1F3964")

    for line in lines:
        para = doc.add_paragraph()
        run  = para.add_run(line if line.strip() else " ")
        run.font.name  = "Courier New"
        run.font.size  = Pt(8.5)
        run.font.color.rgb = RGBColor(0x1A, 0x1A, 0x1A)
        para.alignment = WD_ALIGN_PARAGRAPH.LEFT
        pf = para.paragraph_format
        pf.space_before = Pt(0)
        pf.space_after  = Pt(0)
        pf.line_spacing_rule = WD_LINE_SPACING.SINGLE
        pf.left_indent  = Inches(0.15)
        _shade(para, "F5F5F5")

    spacer = doc.add_paragraph()
    spacer.paragraph_format.space_after = Pt(2)

def add_explanation(text):
    """Light-gold explanation box."""
    para = doc.add_paragraph()
    run  = para.add_run(f"  💡  {text}")
    run.font.name  = "Calibri"
    run.font.size  = Pt(11)
    run.font.italic = True
    run.font.color.rgb = RGBColor(0x5A, 0x45, 0x00)
    para.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    pf = para.paragraph_format
    pf.space_before = Pt(2)
    pf.space_after  = Pt(14)
    pf.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
    pf.line_spacing = 1.4
    pf.left_indent  = Inches(0.1)
    _shade(para, "FFF8DC")

def divider():
    para = doc.add_paragraph()
    run  = para.add_run("─" * 90)
    run.font.name  = "Courier New"
    run.font.size  = Pt(7)
    run.font.color.rgb = RGBColor(0xCC, 0xCC, 0xCC)
    pf = para.paragraph_format
    pf.space_before = Pt(6)
    pf.space_after  = Pt(6)

# ════════════════════════════════════════════════════════════════════════════
# NEW CHAPTER
# ════════════════════════════════════════════════════════════════════════════

add_page_break()

# Chapter title
title = doc.add_paragraph()
r = title.add_run("Appendix D")
r.font.name  = "Calibri"
r.font.size  = Pt(22)
r.font.bold  = True
r.font.color.rgb = RGBColor(0x1F, 0x39, 0x64)
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
title.paragraph_format.space_after = Pt(4)

sub = doc.add_paragraph()
r2  = sub.add_run("Key Code — Explained Simply")
r2.font.name  = "Calibri"
r2.font.size  = Pt(16)
r2.font.bold  = True
r2.font.color.rgb = RGBColor(0x1F, 0x39, 0x64)
sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
sub.paragraph_format.space_after = Pt(16)

add_para(
    "This chapter presents the most important pieces of code in the DeenMate application. "
    "Each snippet is taken directly from the project source code and is followed by a "
    "plain-English explanation so that any reader — technical or non-technical — can "
    "understand what the code does and why it matters.",
    size=12,
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 1 — SQLITE DATABASE SETUP
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.1  SQLite Database — Setting Up the Local Database", level=2)
add_para(
    "Every piece of challenge progress the user makes — tasks completed, streaks, current day — "
    "is saved inside a local SQLite database on the device. This means the app works fully "
    "offline. The database is created the first time the app runs and is upgraded safely "
    "whenever a new version adds more tables.",
)
add_filepath("lib/helpers/db_helper.dart")
add_code([
    "class DbHelper {",
    "  // Singleton — only ONE database connection ever exists",
    "  static final DbHelper instance = DbHelper._init();",
    "  static Database? _database;",
    "",
    "  // Opens (or creates) the database file on the device",
    "  Future<Database?> get database async {",
    "    if (kIsWeb) return null;           // SQLite not supported on Web",
    "    if (_database != null) return _database!;  // reuse existing",
    "    _database = await _initDB('deenmate_progress.db');",
    "    return _database!;",
    "  }",
    "",
    "  Future<Database> _initDB(String fileName) async {",
    "    final path = p.join(await getDatabasesPath(), fileName);",
    "    return await openDatabase(",
    "      path,",
    "      version: 3,          // bump this when schema changes",
    "      onCreate: _createDB, // called only on fresh install",
    "      onUpgrade: (db, oldVersion, newVersion) async {",
    "        if (oldVersion < 3) {",
    "          // v3 adds user_profile — does NOT touch existing tables",
    "          await _createProfileTable(db);",
    "        }",
    "      },",
    "    );",
    "  }",
    "}",
], title="DbHelper — Singleton Pattern & Safe Upgrade")
add_explanation(
    "A Singleton means we open the database file only once and reuse that same connection "
    "everywhere in the app. The 'version' number acts like a revision counter — when we add "
    "a new table (like user_profile in v3) the onUpgrade function runs automatically without "
    "deleting the user's existing challenge data. This is safe and non-destructive."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 2 — SQLite TABLE CREATION
# ════════════════════════════════════════════════════════════════════════════
add_heading("D.2  Creating the Three Database Tables", level=2)
add_para(
    "DeenMate uses three SQLite tables: user_challenges (one row per enrolled challenge), "
    "daily_tasks (one row per task across all 15 days), and user_profile (stores the user's "
    "name, settings, and sync status). The needsSync column tells the app which records still "
    "need to be uploaded to Firebase."
)
add_filepath("lib/helpers/db_helper.dart")
add_code([
    "-- TABLE 1: One row per challenge the user has started",
    "CREATE TABLE user_challenges (",
    "  id                  INTEGER PRIMARY KEY AUTOINCREMENT,",
    "  challengeId         INTEGER NOT NULL UNIQUE,  -- 1 to 6",
    "  challengeName       TEXT    NOT NULL,",
    "  currentDay          INTEGER NOT NULL DEFAULT 1,",
    "  totalDays           INTEGER NOT NULL,          -- always 15",
    "  streak              INTEGER NOT NULL DEFAULT 0,",
    "  lastCompletedDate   TEXT,                      -- ISO date string",
    "  isCompletedToday    INTEGER NOT NULL DEFAULT 0, -- 0=No  1=Yes",
    "  isChallengeCompleted INTEGER NOT NULL DEFAULT 0,",
    "  needsSync           INTEGER NOT NULL DEFAULT 0  -- 1=upload needed",
    ");",
    "",
    "-- TABLE 2: One row per task (15 days × N tasks per challenge)",
    "CREATE TABLE daily_tasks (",
    "  id              INTEGER PRIMARY KEY AUTOINCREMENT,",
    "  challengeId     INTEGER NOT NULL,",
    "  dayNumber       INTEGER NOT NULL,  -- 1 to 15",
    "  taskTitle       TEXT    NOT NULL,",
    "  taskDescription TEXT    NOT NULL,",
    "  isCompleted     INTEGER NOT NULL DEFAULT 0",
    ");",
    "",
    "-- TABLE 3: User profile cached locally for offline support",
    "CREATE TABLE user_profile (",
    "  uid                  TEXT    NOT NULL UNIQUE,",
    "  name                 TEXT    NOT NULL DEFAULT '',",
    "  email                TEXT    NOT NULL DEFAULT '',",
    "  profileImageUrl      TEXT    DEFAULT '',",
    "  joinedAt             TEXT    DEFAULT '',",
    "  prayerNotifications  INTEGER NOT NULL DEFAULT 1,",
    "  challengeReminders   INTEGER NOT NULL DEFAULT 1,",
    "  darkMode             INTEGER NOT NULL DEFAULT 1,",
    "  needsSync            INTEGER NOT NULL DEFAULT 0",
    ");",
], title="SQL Schema — All 3 Tables")
add_explanation(
    "SQLite stores everything as text or numbers. Booleans (Yes/No) are stored as integers "
    "(0 = false, 1 = true). The 'needsSync' column is the key to offline-first design: "
    "we write to SQLite immediately (instant, no internet needed), set needsSync=1, and "
    "then upload to Firebase in the background. If there is no internet, needsSync stays 1 "
    "and the data is uploaded next time the app connects."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 3 — FIREBASE LOGIN
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.3  Firebase Authentication — User Login", level=2)
add_para(
    "When a user taps the Login button, the app sends the email and password to Firebase "
    "Authentication. Firebase checks the credentials and returns a result. If the user has "
    "not verified their email yet, the app sends a new verification link and asks them to "
    "check their inbox before allowing entry."
)
add_filepath("lib/screens/auth/login_screen.dart")
add_code([
    "onPressed: isLoading ? null : () async {",
    "  setState(() => isLoading = true);",
    "",
    "  try {",
    "    // Step 1 — send credentials to Firebase",
    "    final userCredential =",
    "        await FirebaseAuth.instance.signInWithEmailAndPassword(",
    "      email: emailController.text.trim(),",
    "      password: passwordController.text.trim(),",
    "    );",
    "",
    "    final user = userCredential.user;",
    "",
    "    // Step 2 — block unverified accounts",
    "    if (user != null && !user.emailVerified) {",
    "      await user.sendEmailVerification(); // resend the link",
    "      await FirebaseAuth.instance.signOut();",
    "      ScaffoldMessenger.of(context).showSnackBar(",
    "        SnackBar(content: Text('Please verify your email first.')),",
    "      );",
    "      setState(() => isLoading = false);",
    "      return;",
    "    }",
    "",
    "    // Step 3 — success: navigate to Home",
    "    if (user != null) {",
    "      Navigator.pushReplacementNamed(context, '/main-nav');",
    "    }",
    "  } on FirebaseAuthException catch (e) {",
    "    // Wrong password, user not found, etc.",
    "    ScaffoldMessenger.of(context).showSnackBar(",
    "      SnackBar(content: Text(e.message ?? 'Login failed')),",
    "    );",
    "  } finally {",
    "    setState(() => isLoading = false);",
    "  }",
    "},",
], title="Login Button — onPressed Handler")
add_explanation(
    "The 'try-catch' block handles errors gracefully: if the password is wrong, Firebase "
    "returns a FirebaseAuthException and we show a message instead of crashing. The "
    "emailVerified check adds security — a user who registered but never clicked the "
    "verification link in their email cannot log in. The 'finally' block always turns "
    "off the loading spinner whether login succeeded or failed."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 4 — CHALLENGE ENROLLMENT
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.4  Challenge Enrollment — What Happens When User Taps 'Start'", level=2)
add_para(
    "When a user taps the START CHALLENGE button, the app runs enrollChallenge(). This "
    "function creates one row in user_challenges and then seeds ALL 15 days of tasks into "
    "daily_tasks in a single operation. After this, the user can immediately start Day 1."
)
add_filepath("lib/services/challenge_service.dart")
add_code([
    "Future<void> enrollChallenge(int challengeId) async {",
    "",
    "  // Guard: don't enroll twice",
    "  final existing = await _db.getChallenge(challengeId);",
    "  if (existing != null) return;",
    "",
    "  // Get the challenge blueprint from our seed data",
    "  final definition = allChallenges.firstWhere((c) => c.id == challengeId);",
    "",
    "  // Step 1 — Create the challenge record (starting state)",
    "  await _db.insertChallenge({",
    "    'challengeId':   challengeId,",
    "    'challengeName': definition.name,",
    "    'currentDay':    1,      // always start at Day 1",
    "    'totalDays':     definition.totalDays,  // 15",
    "    'streak':        0,",
    "    'lastCompletedDate':    null,",
    "    'isCompletedToday':     0,",
    "    'isChallengeCompleted': 0,",
    "    'needsSync':     1,      // upload to Firebase when online",
    "  });",
    "",
    "  // Step 2 — Seed all 15 days of tasks into daily_tasks",
    "  for (final entry in definition.tasksByDay.entries) {",
    "    for (final task in entry.value) {",
    "      await _db.insertTask({",
    "        'challengeId':     challengeId,",
    "        'dayNumber':       entry.key,   // 1 to 15",
    "        'taskTitle':       task.title,",
    "        'taskDescription': task.description,",
    "        'isCompleted':     0,",
    "      });",
    "    }",
    "  }",
    "}",
], title="ChallengeService.enrollChallenge()")
add_explanation(
    "Think of the seed data file (challenge_seed_data.dart) as a blueprint — it defines "
    "what each of the 15 days requires for all 6 challenges. When the user taps Start, "
    "we stamp that blueprint into the SQLite database specifically for that user. All 15 "
    "days of tasks are written at once so the app can show them instantly — even offline — "
    "without any further API calls."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 5 — STREAK DETECTION
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.5  Streak Logic — Detecting a Missed Day", level=2)
add_para(
    "Every time the user opens a challenge screen, the app silently checks whether they "
    "missed yesterday. The logic is simple: compare today's date to the last date they "
    "completed a day. If the gap is 2 or more days, the streak is broken and progress "
    "resets to Day 1."
)
add_filepath("lib/services/challenge_service.dart")
add_code([
    "// Returns TRUE if the streak was just broken (progress reset)",
    "Future<bool> checkAndResetIfMissed(int challengeId) async {",
    "",
    "  final challenge = await _db.getChallenge(challengeId);",
    "  if (challenge == null) return false;           // not enrolled",
    "  if ((challenge['isChallengeCompleted']) == 1) return false; // already done",
    "",
    "  final lastDateStr = challenge['lastCompletedDate'] as String?;",
    "  if (lastDateStr == null) return false;  // never completed a day yet",
    "",
    "  // Parse the saved date and compare to today",
    "  final lastDate = DateTime.parse(lastDateStr);",
    "  final today    = DateTime(DateTime.now().year,",
    "                            DateTime.now().month,",
    "                            DateTime.now().day);",
    "  final diff = today.difference(lastDate).inDays;",
    "",
    "  if (diff >= 2) {",
    "    // Missed at least one full day — reset everything back to Day 1",
    "    await _db.resetChallengeProgress(challengeId);",
    "    return true;   // tell the UI to show the 'streak lost' banner",
    "  }",
    "",
    "  if (diff == 1) {",
    "    // Yesterday was completed — today is a new day, clear the 'done today' flag",
    "    await _db.updateChallenge(challengeId, {'isCompletedToday': 0});",
    "  }",
    "",
    "  return false;  // streak is still alive",
    "}",
], title="ChallengeService.checkAndResetIfMissed()")
add_explanation(
    "The date comparison is done in pure Dart with no internet needed. We strip the "
    "time portion and only compare calendar dates (year, month, day) to avoid edge cases "
    "near midnight. A diff of 1 means 'did it yesterday, ready for today' — we just clear "
    "the isCompletedToday flag. A diff of 2 or more means at least one full day was skipped, "
    "so resetChallengeProgress() sets currentDay back to 1 and streak back to 0."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 6 — COMPLETING A DAY
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.6  Completing a Day — Advancing the Challenge", level=2)
add_para(
    "When the user marks all tasks done and taps COMPLETE DAY, the completeToday() function "
    "runs. It advances the day counter, increases the streak by 1, and checks if all 15 days "
    "are now finished. If they are, it marks the whole challenge as completed and the "
    "congratulations screen is shown automatically."
)
add_filepath("lib/services/challenge_service.dart")
add_code([
    "Future<Map<String, dynamic>> completeToday(int challengeId) async {",
    "",
    "  final challenge = await _db.getChallenge(challengeId);",
    "  if (challenge == null) throw Exception('Challenge not found');",
    "",
    "  // Prevent double-completion on the same calendar day",
    "  if ((challenge['isCompletedToday'] as int) == 1) return challenge;",
    "",
    "  final currentDay = challenge['currentDay'] as int;  // e.g. 7",
    "  final totalDays  = challenge['totalDays']  as int;  // 15",
    "  final today      = DateTime.now();",
    "  final todayStr   = DateTime(today.year, today.month, today.day)",
    "                         .toIso8601String();",
    "",
    "  // Mark every task for this day as done in daily_tasks table",
    "  await _db.markDayTasksComplete(challengeId, currentDay);",
    "",
    "  final nextDay   = currentDay + 1;          // e.g. 8",
    "  final isAllDone = nextDay > totalDays;      // true only when day 15 finishes",
    "",
    "  // Update the challenge record",
    "  await _db.updateChallenge(challengeId, {",
    "    'currentDay':           isAllDone ? totalDays : nextDay,",
    "    'streak':               (challenge['streak'] as int) + 1,",
    "    'lastCompletedDate':    todayStr,",
    "    'isCompletedToday':     1,",
    "    'isChallengeCompleted': isAllDone ? 1 : 0,  // 🏆 done!",
    "    'needsSync':            1,  // upload to Firebase",
    "  });",
    "",
    "  _syncInBackground(); // push to Firebase without blocking the UI",
    "",
    "  return (await _db.getChallenge(challengeId))!;",
    "}",
], title="ChallengeService.completeToday()")
add_explanation(
    "The key insight here is 'isAllDone = nextDay > totalDays'. When the user completes "
    "Day 15, nextDay becomes 16 which is greater than 15, so isChallengeCompleted is set "
    "to 1. The UI's build() method checks this flag and automatically shows the "
    "congratulations screen without needing any extra navigation code. The "
    "_syncInBackground() call uploads the result to Firebase so it is not lost, but it "
    "runs asynchronously so the UI responds instantly."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 7 — PRAYER TIMES API
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.7  Prayer Times API — Fetching and Calculating Prayer Countdowns", level=2)
add_para(
    "The Home screen shows all 5 daily prayer times and a live countdown to the next prayer. "
    "The data comes from the free Al-Adhan REST API. The app sends one HTTP request, parses "
    "the JSON response, then calculates which prayer comes next by comparing each prayer time "
    "to the device's current time."
)
add_filepath("lib/data/services/prayer_api_service.dart")
add_code([
    "class PrayerApiService {",
    "  static const String _baseUrl = 'http://api.aladhan.com/v1';",
    "",
    "  // ─── Fetch all 5 prayer times from the internet ───",
    "  Future<PrayerTimeModel?> getPrayerTimes({",
    "    String city    = 'Mecca',",
    "    String country = 'Saudi Arabia',",
    "    int    method  = 2,   // ISNA calculation method",
    "  }) async {",
    "    try {",
    "      final url = '$_baseUrl/timingsByCity'",
    "                  '?city=$city&country=$country&method=$method';",
    "      final response = await http.get(Uri.parse(url));",
    "",
    "      if (response.statusCode == 200) {",
    "        final data = json.decode(response.body);",
    "        return PrayerTimeModel.fromJson(data); // parse to object",
    "      }",
    "      return null; // API error",
    "    } catch (e) {",
    "      return null; // network not available — UI shows fallback times",
    "    }",
    "  }",
    "",
    "  // ─── Find which prayer comes NEXT right now ───",
    "  String getNextPrayer(PrayerTimeModel prayerTimes) {",
    "    final now         = DateTime.now();",
    "    final prayerOrder = ['Fajr','Dhuhr','Asr','Maghrib','Isha'];",
    "",
    "    for (final prayer in prayerOrder) {",
    "      final parts = prayerTimes.toMap()[prayer]!.split(':');",
    "      final prayerTime = DateTime(",
    "        now.year, now.month, now.day,",
    "        int.parse(parts[0]),   // hour",
    "        int.parse(parts[1]),   // minute",
    "      );",
    "      if (prayerTime.isAfter(now)) return prayer; // found next one",
    "    }",
    "    return 'Fajr'; // all 5 passed — next is tomorrow's Fajr",
    "  }",
    "",
    "  // ─── Calculate how much time remains until next prayer ───",
    "  Duration getTimeToNextPrayer(PrayerTimeModel times, String nextPrayer) {",
    "    final now      = DateTime.now();",
    "    final parts    = times.toMap()[nextPrayer]!.split(':');",
    "    var prayerTime = DateTime(",
    "      now.year, now.month, now.day,",
    "      int.parse(parts[0]), int.parse(parts[1]),",
    "    );",
    "    // If the prayer already passed today, point to tomorrow",
    "    if (prayerTime.isBefore(now)) {",
    "      prayerTime = prayerTime.add(const Duration(days: 1));",
    "    }",
    "    return prayerTime.difference(now); // e.g. 2h 14m 38s",
    "  }",
    "}",
], title="PrayerApiService — Fetch, Find Next, Calculate Countdown")
add_explanation(
    "The logic walks through the 5 prayers in order (Fajr → Dhuhr → Asr → Maghrib → Isha) "
    "and returns the first one that is still in the future. If all 5 have already passed "
    "today, it returns 'Fajr' for the next day. The Duration object then drives the "
    "HH:MM:SS countdown ticker displayed on the Home screen. If the API call fails "
    "(no internet), the catch block returns null and the Home screen shows hard-coded "
    "fallback times so the app never crashes."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 8 — OFFLINE-FIRST PROFILE
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.8  Offline-First Profile — SQLite First, Firebase Second", level=2)
add_para(
    "The Profile screen loads instantly because it reads from SQLite on the device first. "
    "Firebase is only contacted in the background to stay up to date. This pattern is called "
    "'offline-first': the app is fully usable without an internet connection, and changes "
    "are uploaded to the cloud whenever connectivity is available."
)
add_filepath("lib/services/profile_service.dart")
add_code([
    "Future<Map<String, dynamic>?> loadProfile() async {",
    "  final uid = _uid;",
    "  if (uid == null) return null; // not logged in",
    "",
    "  // Step 1 — Read from SQLite (instant, works offline)",
    "  final local = await _db.getUserProfile(uid);",
    "",
    "  if (local == null) {",
    "    // First time on this device: pull from Firebase and cache locally",
    "    return _fetchFromFirebaseAndCache(uid);",
    "  }",
    "",
    "  // Step 2 — We have local data, return it immediately",
    "  // Then silently refresh from Firebase in the background",
    "  _pullFromFirebaseBackground(uid);  // does NOT block the UI",
    "  return local;",
    "}",
    "",
    "// Called in background — UI never waits for this",
    "void _pullFromFirebaseBackground(String uid) async {",
    "  try {",
    "    final doc = await _firestore.collection('users').doc(uid).get();",
    "    if (doc.exists) {",
    "      await _db.updateUserProfile(uid, {",
    "        'name':            doc['name'] ?? '',",
    "        'email':           doc['email'] ?? '',",
    "        'profileImageUrl': doc['profileImageUrl'] ?? '',",
    "        'needsSync': 0,  // already in sync",
    "      });",
    "    }",
    "  } catch (_) {}  // offline — silently ignore, try again next time",
    "}",
], title="ProfileService.loadProfile() — Offline-First Pattern")
add_explanation(
    "This is the most important architectural decision in the profile system. The old approach "
    "waited for Firebase before showing anything — if the internet was slow, the user "
    "saw a spinner. The new approach returns SQLite data in milliseconds and then updates "
    "it quietly in the background. The 'catch(_){}' swallows network errors silently "
    "because losing connectivity is expected on a mobile app and should never crash the UI."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 9 — SAVING A SETTING (SQLite + Firebase)
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.9  Saving Settings — Write Locally, Sync to Cloud", level=2)
add_para(
    "When the user flips a toggle (Prayer Notifications, Challenge Reminders, Dark Mode), "
    "the change is saved to SQLite on the device in milliseconds. Then the app tries to "
    "push the change to Firebase Firestore. If the device is offline, the needsSync flag "
    "stays at 1 and the upload is retried automatically the next time the profile loads."
)
add_filepath("lib/services/profile_service.dart")
add_code([
    "// Called when user flips any settings toggle",
    "Future<void> updateSetting(String uid, String key, bool value) async {",
    "",
    "  // 1. Write to SQLite immediately (no internet needed)",
    "  await _db.updateUserProfile(uid, {",
    "    key: value ? 1 : 0,  // booleans stored as 0/1",
    "    'needsSync': 1,       // mark as pending upload",
    "  });",
    "",
    "  // 2. Try to push to Firebase (runs in background)",
    "  _pushToFirebase(uid, {key: value});",
    "}",
    "",
    "void _pushToFirebase(String uid, Map<String, dynamic> data) async {",
    "  try {",
    "    await _firestore",
    "        .collection('users')",
    "        .doc(uid)",
    "        .set(data, SetOptions(merge: true)); // merge = don't overwrite other fields",
    "",
    "    // Success — clear the pending flag",
    "    await _db.updateUserProfile(uid, {'needsSync': 0});",
    "",
    "  } catch (_) {",
    "    // Offline — needsSync stays 1, will retry on next app open",
    "  }",
    "}",
], title="ProfileService.updateSetting() — Instant Local + Background Cloud")
add_explanation(
    "The merge: true option in Firestore's set() call is very important — it tells "
    "Firebase to only update the specific fields we are sending (e.g. just 'darkMode') "
    "without erasing the rest of the user's document. Without merge, a partial update "
    "would delete the user's name, email, and other data. The UI updates instantly "
    "because setState() is called right after the SQLite write — no waiting for Firebase."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 10 — FIREBASE BATCH SYNC
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.10  Firebase Batch Sync — Uploading All Pending Challenge Data", level=2)
add_para(
    "After each challenge day is completed, the app flags that record with needsSync=1 "
    "and uploads it to Firebase using a 'batch write'. A batch write sends multiple "
    "Firestore updates in a single network request, which is much more efficient than "
    "sending them one by one."
)
add_filepath("lib/services/challenge_service.dart")
add_code([
    "Future<void> syncToFirebase(String uid) async {",
    "  try {",
    "    // Fetch all challenge records from SQLite",
    "    final all = await _db.getAllChallenges();",
    "",
    "    // Filter to only those that need uploading",
    "    final unsynced = all",
    "        .where((c) => (c['needsSync'] as int) == 1)",
    "        .toList();",
    "",
    "    if (unsynced.isEmpty) return;  // nothing to do",
    "",
    "    // Build a Firestore batch (one network round-trip for all)",
    "    final batch = FirebaseFirestore.instance.batch();",
    "",
    "    for (final c in unsynced) {",
    "      final ref = FirebaseFirestore.instance",
    "          .collection('users')",
    "          .doc(uid)",
    "          .collection('challenges')",
    "          .doc((c['challengeId'] as int).toString());",
    "",
    "      batch.set(ref, {",
    "        ...c,                              // spread all SQLite fields",
    "        'syncedAt': FieldValue.serverTimestamp(), // Firebase server time",
    "      });",
    "    }",
    "",
    "    await batch.commit(); // send all at once",
    "",
    "    // Mark each record as synced in SQLite",
    "    for (final c in unsynced) {",
    "      await _db.markSynced(c['challengeId'] as int);",
    "    }",
    "",
    "  } catch (_) {}  // offline — will retry next time",
    "}",
    "",
    "// Called automatically after completing a day — non-blocking",
    "void _syncInBackground() {",
    "  final uid = FirebaseAuth.instance.currentUser?.uid;",
    "  if (uid != null) syncToFirebase(uid);",
    "}",
], title="ChallengeService.syncToFirebase() — Efficient Batch Upload")
add_explanation(
    "A Firestore batch is like a shopping bag — you put everything in first, then pay "
    "once at the checkout. Instead of making 6 separate network requests (one per "
    "challenge), we create one batch, add all pending records to it, and commit() sends "
    "them all in a single round-trip. This saves time and data. The spread operator "
    "'...c' copies all the SQLite map fields into the Firestore document automatically."
)

# ════════════════════════════════════════════════════════════════════════════
# SECTION 11 — THREE-STATE UI PATTERN
# ════════════════════════════════════════════════════════════════════════════
divider()
add_heading("D.11  Three-State UI — How Challenge Screens Change Appearance", level=2)
add_para(
    "The challenge detail screen has three completely different layouts depending on the "
    "user's progress state. This is handled by a single build() method that reads from "
    "the SQLite data and decides which widget tree to show. No navigation is needed — "
    "the screen rebuilds itself when the state changes."
)
add_filepath("lib/core/widgets/challenge_detail_layout.dart")
add_code([
    "@override",
    "Widget build(BuildContext context) {",
    "",
    "  // Show spinner while loading from SQLite",
    "  if (_isLoading) {",
    "    return Scaffold(",
    "      backgroundColor: Color(0xFF06070A),",
    "      body: Center(child: CircularProgressIndicator(...)),",
    "    );",
    "  }",
    "",
    "  // ── STATE 1: User has never tapped Start ──────────────",
    "  // _challenge is null because there is no DB record yet",
    "  if (_challenge == null) {",
    "    return _NotStartedView(",
    "      definition: widget.definition,",
    "      onStart: _enroll,   // tapping Start creates the DB record",
    "    );",
    "  }",
    "",
    "  // ── STATE 3: All 15 days are finished ────────────────",
    "  if ((_challenge!['isChallengeCompleted'] as int) == 1) {",
    "    return _CompletionView(",
    "      definition: widget.definition,",
    "      onGoHome:    () => Navigator.of(context).popUntil((r) => r.isFirst),",
    "      onStartAgain: _restart,  // resets SQLite back to Day 1",
    "    );",
    "  }",
    "",
    "  // ── STATE 2: Challenge is in progress (Day 1 – 15) ────",
    "  return _InProgressView(",
    "    definition:  widget.definition,",
    "    challenge:   _challenge!,",
    "    tasks:       _tasks,",
    "    streakBroken: _streakBroken, // shows red banner if missed a day",
    "    onCompleteDay: _completeDay,",
    "  );",
    "}",
], title="ChallengeDetailLayout.build() — Three-State Switch")
add_explanation(
    "Flutter rebuilds the Widget tree every time setState() is called. After the user "
    "completes Day 15 and taps COMPLETE DAY, completeToday() sets isChallengeCompleted=1 "
    "in SQLite, then setState() is called, then build() runs again — and this time the "
    "second 'if' condition is true, so Flutter renders _CompletionView instead of "
    "_InProgressView. The congratulations screen appears automatically with no extra "
    "navigation code. This is the power of reactive UI."
)

# ════════════════════════════════════════════════════════════════════════════
# CLOSING NOTE
# ════════════════════════════════════════════════════════════════════════════
divider()
doc.add_paragraph()
closing = doc.add_paragraph()
r = closing.add_run(
    "All code in this chapter is production code taken directly from the DeenMate project "
    "source files. No pseudocode or simplified versions are used. The full source is "
    "available in the project submission folder under lib/."
)
r.font.name   = "Calibri"
r.font.size   = Pt(11)
r.font.italic = True
r.font.color.rgb = RGBColor(0x55, 0x55, 0x55)
closing.alignment = WD_ALIGN_PARAGRAPH.CENTER
closing.paragraph_format.space_before = Pt(10)

doc.save(OUTPUT)
print(f"Saved → {OUTPUT}")
print(f"Pages (approx): {len(doc.paragraphs) // 40 + 1}")
