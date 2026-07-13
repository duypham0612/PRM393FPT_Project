import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kamicraft.db');
    return _database!;
  }

  // --- HÀM KHỞI TẠO ĐỒNG BỘ: TỰ ĐỘNG CHUYỂN ĐỔI MÔI TRƯỜNG CHROME VÀ MOBILE ---
  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      var databaseFactory = databaseFactoryFfiWeb;
      return await databaseFactory.openDatabase(
        filePath,
        options: OpenDatabaseOptions(
          version: 2,
          onCreate: _createDB,
          onUpgrade: _onUpgrade,
        ),
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // --- HÀM TẠO BẢNG VÀ NẠP DỮ LIỆU BAN ĐẦU ---
  Future _createDB(Database db, int version) async {
    // 1. Tạo bảng Quản lý Tài khoản Người dùng
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT UNIQUE,
        password TEXT,
        id_cloud TEXT
      )
    ''');

    // 2. Tạo bảng Danh sách mẫu Origami
    await db.execute('''
      CREATE TABLE origami_models (
        id TEXT PRIMARY KEY,
        name TEXT,
        category TEXT,
        difficulty TEXT,
        duration INTEGER,
        image_url TEXT,
        paper_size TEXT
      )
    ''');

    // 3. Tạo bảng Các bước hướng dẫn chi tiết
    await db.execute('''
      CREATE TABLE tutorials (
        id TEXT PRIMARY KEY,
        model_id TEXT,
        step_number INTEGER,
        media_url TEXT,
        caption TEXT
      )
    ''');

    // 4. Tạo bảng Nhật ký lịch sử học tập tập trung
    await db.execute('''
      CREATE TABLE learning_history (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        model_id TEXT,
        status TEXT,
        updated_at TEXT,
        is_synced INTEGER
      )
    ''');

    // 5. Tạo bảng Yêu thích
    await db.execute('''
      CREATE TABLE favorites (
        user_id TEXT,
        model_id TEXT,
        PRIMARY KEY (user_id, model_id)
      )
    ''');

    // 6. Tạo bảng Nhật ký ảnh quá trình (Phòng trường hợp cài mới hoàn toàn)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT,
        model_id TEXT,
        image_path TEXT,
        timestamp TEXT
      )
    ''');

    // --- NẠP DỮ LIỆU MẶC ĐỊNH (SEED DATA) ---
    await db.rawInsert("INSERT INTO users(id, username, password) VALUES('user_A', 'hao_origami', 'hao123')");
    await db.rawInsert("INSERT INTO users(id, username, password) VALUES('user_B', 'guest_origami', 'guest123')");

    await db.rawInsert("INSERT INTO origami_models(id, name, category, difficulty, duration, image_url, paper_size) VALUES('m1', 'Origami Crane', 'Animals', 'Medium', 10, 'https://i.postimg.cc/zfz81ZWG/Screenshot-2026-06-11-101203.png', '15x15 cm')");
    await db.rawInsert("INSERT INTO origami_models(id, name, category, difficulty, duration, image_url, paper_size) VALUES('m2', 'Paper Rose', 'Flowers', 'Hard', 15, 'https://i.postimg.cc/bJLjCGWX/Screenshot-2026-06-11-075943.png', '20x20 cm')");
    await db.rawInsert("INSERT INTO origami_models(id, name, category, difficulty, duration, image_url, paper_size) VALUES('m3', 'Origami Shuriken', 'Toys', 'Easy', 10, 'https://i.postimg.cc/SKvW4jcX/550px-nowatermark-Fold-an-Origami-Star-(Shuriken)-Step-17-Version-4.jpg', '15x15 cm')");

    // Shuriken (m3)
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t1', 'm3', 1, 'https://i.postimg.cc/dDMNn4WF/Screenshot-2026-06-11-035403.png', 'Bước 1: Chuẩn bị giấy. Chuẩn bị hai tờ giấy hình vuông có kích thước bằng nhau (khoảng 15 x 15 cm), mỗi tờ một màu (một tờ màu xanh và một tờ màu đỏ).')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t2', 'm3', 2, 'https://i.postimg.cc/fLm8yxzC/Screenshot-2026-06-11-040204.png', 'Bước 2 & 3: Gấp đôi tạo nếp. Mảnh màu xanh (Unit 1): Gấp đôi tờ giấy theo chiều ngang từ trên xuống dưới, sau đó mở ra để lấy nếp. Mảnh màu đỏ (Unit 2): Làm tương tự như mảnh màu xanh, gấp đôi để tạo dải giấy hình chữ nhật.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t3', 'm3', 3, 'https://i.postimg.cc/hPS24zHX/Screenshot-2026-06-11-040254.png', 'Bước 4: Gấp góc cho mảnh thứ nhất (Màu xanh). Đặt dải giấy màu xanh nằm ngang. Gấp góc phía trên bên trái xuống dưới. Gấp góc phía dưới bên phải lên trên để tạo thành hai hình tam giác ngược hướng nhau ở hai đầu.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t4', 'm3', 4, 'https://i.postimg.cc/9F8YWxPf/Screenshot-2026-06-11-044521.png', 'Bước 5: Gấp góc đối xứng cho mảnh thứ hai (Màu đỏ). Lưu ý quan trọng: Để hai mảnh có thể khớp vào nhau, bạn phải gấp mảnh màu đỏ đối xứng ngược lại với mảnh màu xanh. Gấp góc phía dưới bên trái lên trên. Gấp góc phía trên bên phải xuống dưới.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t5', 'm3', 5, 'https://i.postimg.cc/KYnTgQTM/Screenshot-2026-06-11-044704.png', 'Bước 6 & 7: Gấp hoàn thiện hai mảnh đơn lẻ. Mảnh màu xanh (Bước 6): Tiếp tục gấp hai đầu tam giác vào trong theo đường chéo để tạo thành một hình giống như chữ \"S\" hoặc hai hình tam giác chụm đỉnh. Mảnh màu đỏ (Bước 7): Làm tương tự nhưng theo chiều ngược lại để tạo thành hình đối xứng với mảnh màu xanh.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t6', 'm3', 6, 'https://i.postimg.cc/2yXLfKsW/Screenshot-2026-06-11-044738.png', 'Bước 8: Đặt chéo hai mảnh lên nhau. Đặt mảnh màu xanh nằm ngang bên dưới. Đặt mảnh màu đỏ nằm dọc lên trên sao cho chúng vuông góc và tạo thành một hình chữ thập (+) ở chính giữa.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t7', 'm3', 7, 'https://i.postimg.cc/1t3z5Kcb/Screenshot-2026-06-11-045013.png', 'Bước 9 & 10: Gài các góc để liên kết (Interlocking). Bước 9: Gấp đỉnh tam giác bên dưới của mảnh màu xanh lên trên và gài nó vào khe túi của mảnh màu đỏ. Bước 10: Tiếp tục gấp đỉnh tam giác phía trên của mảnh màu xanh xuống và gài chặt vào khe đối diện.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t8', 'm3', 8, 'https://i.postimg.cc/Sx4YbC53/Screenshot-2026-06-11-045159.png', 'Bước 11: Lật mặt và gài các góc còn lại. Lật ngược bộ giấy lại. Lặp lại thao tác gài các đầu tam giác còn thừa của mảnh màu đỏ vào các khe túi của mảnh màu xanh một cách cẩn thận và chắc chắn.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t9', 'm3', 9, 'https://i.postimg.cc/XvHr5hJG/Screenshot-2026-06-11-045228.png', 'Bước 12: Hoàn thiện. Miết phẳng các cạnh và góc giấy. Giờ đây bạn đã có một chiếc phi tiêu Shuriken hoàn chỉnh với các cánh xen kẽ hai màu xanh - đỏ vô cùng đẹp mắt!')");

    // Paper Rose (m2)
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t10', 'm2', 1, 'https://i.postimg.cc/nzrmrmvN/Screenshot-2026-06-11-074512.png', 'Bước 1: Chuẩn bị một tờ giấy vuông màu hồng (khoảng 15 x 15 cm), bút chì và thước.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t11', 'm2', 2, 'https://i.postimg.cc/PqRWmKrH/Screenshot-2026-06-11-074941.png', 'Bước 2: Tạo nếp dọc. Gấp và mở để tạo các nếp gấp dọc song song cách đều nhau.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t12', 'm2', 3, 'https://i.postimg.cc/WzM0cvmd/Screenshot-2026-06-11-075028.png', 'Bước 3: Tạo nếp ngang. Lặp lại để tạo các nếp gấp ngang, chia giấy thành lưới ô vuông.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t13', 'm2', 4, 'https://i.postimg.cc/kMxS47ST/Screenshot-2026-06-11-075247.png', 'Bước 4: Gấp chéo (diagonal folds). Gấp chéo qua trung tâm để tạo nếp chéo chính.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t14', 'm2', 5, 'https://i.postimg.cc/pXRF53Yz/Screenshot-2026-06-11-075318.png', 'Bước 5: Gấp các cạnh vào tâm. Gấp bốn cạnh của tờ giấy vào tâm.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t15', 'm2', 6, 'https://i.postimg.cc/sg2GwSLf/Screenshot-2026-06-11-075348.png', 'Bước 6: Xoắn tâm. Xoắn tâm giấy để tạo độ phồng cho bông hoa.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t16', 'm2', 7, 'https://i.postimg.cc/90JF7gC0/Screenshot-2026-06-11-075637.png', 'Bước 7: Định hình cánh hoa thành các cánh hoa chính.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t17', 'm2', 8, 'https://i.postimg.cc/QxdM3DJm/Screenshot-2026-06-11-075703.png', 'Bước 8: Uốn các đầu nhọn của cánh hoa và uốn cong để tạo độ tự nhiên.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('t18', 'm2', 9, 'https://i.postimg.cc/3RZ3sf4Q/Screenshot-2026-06-11-075735.png', 'Bước 9: Tạo nếp cho đài hoa. Tạo các nếp gấp ở đáy để giữ hình dạng hoa chắc chắn.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('m19', 'm2', 10, 'https://i.postimg.cc/pXSPMFTn/Screenshot-2026-06-11-075757.png', 'Bước 10: Gấp đài hoa xanh. Gấp một mảnh giấy xanh nhỏ thành đài hoa hình sao.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('m20', 'm2', 11, 'https://i.postimg.cc/vmFMcwfK/Screenshot-2026-06-11-075826.png', 'Bước 11: Gắn đài hoa vào đáy của bông hoa hồng.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('m21', 'm2', 12, 'https://i.postimg.cc/pTPHJQ0K/Screenshot-2026-06-11-075907.png', 'Bước 12: Hoàn thiện! Một bông hoa hồng origami tuyệt đẹp.')");

    // Origami Crane (m1)
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('m22', 'm1', 1, 'https://i.postimg.cc/wBGP4SQP/Screenshot-2026-06-11-100430.png', 'Bước 1: Chuẩn bị một tờ giấy hình vuông (Origami paper).')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('m23', 'm1', 2, 'https://i.postimg.cc/tCNcG1zk/Screenshot-2026-06-11-100459.png', 'Bước 2 & 3: Gấp chéo tờ giấy theo hai đường chéo và gấp đôi theo chiều ngang/dọc để tạo nếp.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('m24', 'm1', 3, 'https://i.postimg.cc/d3BjpCKV/Screenshot-2026-06-11-100644.png', 'Bước 4, 5 & 6: Đẩy hai góc bên trái và bên phải thu vào tâm tạo thành một hình vuông nhỏ hơn.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('m25', 'm1', 4, 'https://i.postimg.cc/7hmSmyg3/Screenshot-2026-06-11-100751.png', 'Bước 7, 8 & 9: Gấp hai cạnh bên ngoài trùng vào đường thẳng ở chính giữa, làm cả hai mặt.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('m26', 'm1', 5, 'https://i.postimg.cc/QxFFR5D9/Screenshot-2026-06-11-100917.png', 'Bước 10, 11 & 12: Nhấc mặt giấy phía trên lên, mở rộng ra tạo thành hình thoi dài.')");
    await db.rawInsert("INSERT INTO tutorials(id, model_id, step_number, media_url, caption) VALUES('m27', 'm1', 6, 'https://i.postimg.cc/W48pDbj1/Screenshot-2026-06-11-101059.png', 'Bước 13, 14 & 15: Gấp ngược hai nhánh dưới lên làm đầu/đuôi, uốn cánh và hoàn thiện chú hạc giấy.')");
  }

  // 🟢 HÀM ĐƯỢC ĐẶT RIÊNG BIỆT CHUẨN CẤP ĐỘ LỚP
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_records (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT,
          model_id TEXT,
          image_path TEXT,
          timestamp TEXT
        )
      ''');
      print("🚀 [SQL UPGRADE] Đã nâng cấp và ép buộc tạo thành công bảng user_records!");
    }
  }

  // ==================== HÀM XỬ LÝ NGHIỆP VỤ (CRUD) ====================

  Future<int> registerUser(String username, String password) async {
    final db = await instance.database;
    try {
      final String id = DateTime.now().millisecondsSinceEpoch.toString();
      return await db.insert('users', {
        'id': id,
        'username': username,
        'password': password,
      });
    } catch (e) {
      return -1;
    }
  }

  Future<Map<String, dynamic>?> loginUser(String username, String password) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> results = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<bool> isFavorite(String userId, String modelId) async {
    final db = await instance.database;
    final res = await db.query(
      'favorites',
      where: 'user_id = ? AND model_id = ?',
      whereArgs: [userId, modelId],
    );
    return res.isNotEmpty;
  }

  Future<bool> toggleFavorite(String userId, String modelId) async {
    final db = await instance.database;
    bool alreadyFav = await isFavorite(userId, modelId);
    if (alreadyFav) {
      await db.delete(
        'favorites',
        where: 'user_id = ? AND model_id = ?',
        whereArgs: [userId, modelId],
      );
      return false;
    } else {
      await db.insert('favorites', {'user_id': userId, 'model_id': modelId});
      return true;
    }
  }

  Future<List<Map<String, dynamic>>> getFavoriteModels(String userId) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> favs = await db.query(
      'favorites',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (favs.isEmpty) return [];

    List<String> ids = favs.map((f) => "'${f['model_id']}'").toList();
    return await db.rawQuery(
      'SELECT * FROM origami_models WHERE id IN (${ids.join(',')})',
    );
  }

  Future<int> insertUserRecord(String userId, String modelId, String imagePath) async {
    try {
      final db = await instance.database;

      String standardizedModelId = modelId;
      if (modelId == 'Origami Crane') standardizedModelId = 'm1';
      if (modelId == 'Paper Rose') standardizedModelId = 'm2';
      if (modelId == 'Origami Shuriken') standardizedModelId = 'm3';

      return await db.insert('user_records', {
        'user_id': userId,
        'model_id': standardizedModelId,
        'image_path': imagePath,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print("❌ [SQL Error] Không thể chèn dữ liệu vào bảng user_records: $e");
      return -1;
    }
  }

  Future<List<Map<String, dynamic>>> getUserRecords(String userId, String modelId) async {
    try {
      final db = await instance.database;

      String standardizedModelId = modelId;
      if (modelId == 'Origami Crane') standardizedModelId = 'm1';
      if (modelId == 'Paper Rose') standardizedModelId = 'm2';
      if (modelId == 'Origami Shuriken') standardizedModelId = 'm3';

      print("🎯 [SQL Query] Đang tìm kiếm nhật ký ảnh cho User: $userId | Model: $standardizedModelId");

      return await db.query(
        'user_records',
        where: 'user_id = ? AND model_id = ?',
        whereArgs: [userId, standardizedModelId],
        orderBy: 'id DESC',
      );
    } catch (e) {
      print("❌ [SQL Error] Thất bại tại hàm getUserRecords: $e");
      return [];
    }
  }

  Future<int> deleteUserRecord(int id) async {
    final db = await instance.database;
    return await db.delete(
      'user_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}