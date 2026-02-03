---
name: "image-processing-ocr"
description: "Implements image processing and OCR text recognition for scanning papers and articles. Invoke when adding camera scan functionality or text extraction features."
---

# 图像处理与OCR识别

## 功能描述

本技能用于实现AI英语学习App的图像处理和OCR文字识别功能，支持手机拍照扫描试卷和文章，提取其中的文字内容用于后续的词汇分析。所有实现均基于Flutter前端，不依赖后端服务。

## 技术实现

### 相机功能

```dart
// 相机服务
class CameraService {
  static List<CameraDescription> _cameras = [];
  static CameraController? _controller;
  static int _selectedCameraIndex = 0;

  // 初始化相机
  static Future<void> initializeCameras() async {
    _cameras = await availableCameras();
  }

  // 获取可用相机列表
  static List<CameraDescription> get availableCameras => _cameras;

  // 创建相机控制器
  static CameraController createController({
    CameraDescription? camera,
    ResolutionPreset resolution = ResolutionPreset.high,
  }) {
    final selectedCamera = camera ?? _cameras[_selectedCameraIndex];
    return CameraController(
      selectedCamera,
      resolution,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
  }

  // 初始化控制器
  static Future<void> initializeController(CameraController controller) async {
    await controller.initialize();
  }

  // 切换相机
  static Future<void> switchCamera(CameraController controller) async {
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    final newCamera = _cameras[_selectedCameraIndex];
    
    await controller.dispose();
    _controller = createController(camera: newCamera);
    await initializeController(_controller!);
  }

  // 拍照
  static Future<XFile> takePicture(CameraController controller) async {
    if (!controller.value.isInitialized) {
      throw Exception('相机未初始化');
    }
    
    return await controller.takePicture();
  }

  // 释放控制器
  static Future<void> disposeController(CameraController controller) async {
    await controller.dispose();
  }

  // 检查相机权限
  static Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    return status == PermissionStatus.granted;
  }

  // 请求相机权限
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status == PermissionStatus.granted;
  }

  // 检查闪光灯是否可用
  static bool isFlashAvailable(CameraDescription camera) {
    return camera.lensDirection == CameraLensDirection.back;
  }
}
```

### 图片选择功能

```dart
// 图片选择服务
class ImagePickerService {
  // 从相机拍照
  static Future<XFile?> pickFromCamera() async {
    final permissionStatus = await Permission.camera.status;
    if (permissionStatus != PermissionStatus.granted) {
      final newStatus = await Permission.camera.request();
      if (newStatus != PermissionStatus.granted) {
        throw Exception('相机权限被拒绝');
      }
    }
    
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1280,
      maxHeight: 720,
      imageQuality: 85,
    );
    
    return image;
  }

  // 从相册选择
  static Future<XFile?> pickFromGallery() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 90,
    );
    
    return image;
  }

  // 显示选择对话框
  static Future<XFile?> showImageSourceDialog(BuildContext context) async {
    return await showDialog<XFile>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('选择图片来源'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text('拍照'),
              onTap: () async {
                Navigator.pop(context);
                final image = await pickFromCamera();
                if (image != null) {
                  Navigator.pop(context, image);
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text('从相册选择'),
              onTap: () async {
                Navigator.pop(context);
                final image = await pickFromGallery();
                if (image != null) {
                  Navigator.pop(context, image);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
```

### 图像处理

```dart
// 图像处理服务
class ImageProcessingService {
  // 预处理图像以提高OCR准确率
  static Future<Uint8List> preprocessImage(Uint8List imageBytes) async {
    final image = img.decodeImage(imageBytes);
    if (image == null) {
      throw Exception('无法解码图像');
    }

    // 转换为灰度图像
    final grayImage = img.grayscale(image);

    // 对比度增强
    final enhancedImage = _adjustContrast(grayImage, contrast: 1.5);

    // 二值化处理
    final binaryImage = _threshold(enhancedImage, threshold: 128);

    // 降噪处理
    final denoisedImage = _removeNoise(binaryImage, radius: 1);

    // 编码为PNG
    final processedBytes = img.encodePng(denoisedImage);
    
    return processedBytes;
  }

  // 调整对比度
  static img.Image _adjustContrast(img.Image image, {double contrast = 1.0}) {
    final result = img.Image(image.width, image.height);
    
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final r = ((pixel.r - 128) * contrast + 128).clamp(0, 255).toInt();
        final g = ((pixel.g - 128) * contrast + 128).clamp(0, 255).toInt();
        final b = ((pixel.b - 128) * contrast + 128).clamp(0, 255).toInt();
        result.setPixel(x, y, img.getColor(r, g, b));
      }
    }
    
    return result;
  }

  // 二值化处理
  static img.Image _threshold(img.Image image, {int threshold = 128}) {
    final result = img.Image(image.width, image.height);
    
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = (pixel.r + pixel.g + pixel.b) ~/ 3;
        final binary = gray > threshold ? 255 : 0;
        result.setPixel(x, y, img.getColor(binary, binary, binary));
      }
    }
    
    return result;
  }

  // 降噪处理
  static img.Image _removeNoise(img.Image image, {int radius = 1}) {
    final result = img.Image(image.width, image.height);
    
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        int whiteCount = 0;
        int blackCount = 0;
        
        for (int dy = -radius; dy <= radius; dy++) {
          for (int dx = -radius; dx <= radius; dx++) {
            final nx = (x + dx).clamp(0, image.width - 1);
            final ny = (y + dy).clamp(0, image.height - 1);
            final pixel = image.getPixel(nx, ny);
            final gray = (pixel.r + pixel.g + pixel.b) ~/ 3;
            
            if (gray > 128) {
              whiteCount++;
            } else {
              blackCount++;
            }
          }
        }
        
        final dominant = whiteCount > blackCount ? 255 : 0;
        result.setPixel(x, y, img.getColor(dominant, dominant, dominant));
      }
    }
    
    return result;
  }

  // 裁剪图像
  static Future<Uint8List> cropImage(
    Uint8List imageBytes, 
    Rect cropArea,
  ) async {
    final image = img.decodeImage(imageBytes);
    if (image == null) {
      throw Exception('无法解码图像');
    }
    
    final x = cropArea.left.toInt().clamp(0, image.width - 1);
    final y = cropArea.top.toInt().clamp(0, image.height - 1);
    final width = cropArea.width.toInt().clamp(1, image.width - x);
    final height = cropArea.height.toInt().clamp(1, image.height - y);
    
    final croppedImage = img.copyInto(image, dstX: 0, dstY: 0,
      srcX: x, srcY: y, srcW: width, srcH: height);
    
    return img.encodePng(croppedImage);
  }

  // 旋转图像
  static Future<Uint8List> rotateImage(
    Uint8List imageBytes, 
    double angle,
  ) async {
    final image = img.decodeImage(imageBytes);
    if (image == null) {
      throw Exception('无法解码图像');
    }
    
    final rotatedImage = img.copyRotate(image, angle);
    return img.encodePng(rotatedImage);
  }

  // 调整图像大小
  static Future<Uint8List> resizeImage(
    Uint8List imageBytes, 
    {int? maxWidth, int? maxHeight},
  ) async {
    final image = img.decodeImage(imageBytes);
    if (image == null) {
      throw Exception('无法解码图像');
    }
    
    int newWidth = image.width;
    int newHeight = image.height;
    
    if (maxWidth != null && newWidth > maxWidth) {
      newHeight = (newHeight * maxWidth / newWidth).round();
      newWidth = maxWidth;
    }
    
    if (maxHeight != null && newHeight > maxHeight) {
      newWidth = (newWidth * maxHeight / newHeight).round();
      newHeight = maxHeight;
    }
    
    final resizedImage = img.copyResize(image, width: newWidth, height: newHeight);
    return img.encodePng(resizedImage);
  }

  // 将Bytes转换为Image widget
  static Image bytesToImage(Uint8List bytes) {
    return Image.memory(bytes);
  }

  // 将Bytes转换为File
  static Future<File> bytesToFile(
    Uint8List bytes, 
    String fileName,
  ) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file;
  }
}
```

### OCR识别

```dart
// OCR识别服务
class OcrService {
  // 使用Tesseract进行OCR识别
  static Future<String> performOcrWithTesseract(
    Uint8List imageBytes, {
    String language = 'eng',
  }) async {
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/ocr_image.png');
    await tempFile.writeAsBytes(imageBytes);
    
    final tesseract = TesseractOcr();
    final text = await tesseract.extractText(
      tempFile.path,
      language: language,
    );
    
    // 清理临时文件
    await tempFile.delete();
    
    return text;
  }

  // 使用Google ML Kit进行OCR识别
  static Future<String> performOcrWithMLKit(Uint8List imageBytes) async {
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/ocr_image.png');
    await tempFile.writeAsBytes(imageBytes);
    
    final inputImage = InputImage.fromFile(tempFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    
    final RecognizedText recognizedText = 
        await textRecognizer.processImage(inputImage);
    
    // 清理临时文件
    await tempFile.delete();
    await textRecognizer.close();
    
    return recognizedText.text;
  }

  // 使用在线API进行OCR识别
  static Future<String> performOcrWithApi(Uint8List imageBytes) async {
    final uri = Uri.parse('https://api.ocr.space/parse/image');
    final request = http.MultipartRequest('POST', uri);
    
    request.fields['apikey'] = 'helloworld'; // 使用免费的OCR.space API
    request.fields['language'] = 'eng';
    request.fields['detectOrientation'] = 'true';
    request.fields['OCREngine'] = '2';
    
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: 'image.png',
      ),
    );
    
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    
    final data = jsonDecode(responseBody);
    
    if (data['IsErroredOnProcessing'] == true) {
      throw Exception('OCR识别失败: ${data['ErrorMessage']}');
    }
    
    final parsedResults = data['ParsedResults'] as List;
    if (parsedResults.isEmpty) {
      return '';
    }
    
    return parsedResults[0]['ParsedText'] as String;
  }

  // 智能OCR识别（优先使用本地，失败时回退到在线）
  static Future<String> performSmartOcr(Uint8List imageBytes) async {
    try {
      // 优先尝试本地ML Kit
      return await performOcrWithMLKit(imageBytes);
    } catch (e) {
      print('ML Kit OCR失败，尝试Tesseract: $e');
      
      try {
        // 尝试本地Tesseract
        return await performOcrWithTesseract(imageBytes);
      } catch (e) {
        print('Tesseract OCR失败，尝试在线API: $e');
        
        // 最后尝试在线API
        return await performOcrWithApi(imageBytes);
      }
    }
  }

  // 文本后处理
  static String postProcessText(String text) {
    // 移除多余的空白字符
    final normalizedText = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    
    // 修复常见的OCR错误
    final fixedText = normalizedText
        .replaceAll('|', 'I')
        .replaceAll('0', 'o')
        .replaceAll('1', 'l')
        .replaceAll('5', 'S')
        .replaceAll('8', 'B');
    
    return fixedText;
  }
}
```

### 扫描文档管理

```dart
// 扫描文档服务
class ScanDocumentService {
  static const String _scansDir = 'scanned_documents';

  // 保存扫描记录
  static Future<ScanRecord> saveScan({
    required Uint8List imageBytes,
    required String extractedText,
    String? title,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final scansDir = Directory('${directory.path}/$_scansDir');
    
    if (!await scansDir.exists()) {
      await scansDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'scan_$timestamp.png';
    final imageFile = File('${scansDir.path}/$fileName');
    await imageFile.writeAsBytes(imageBytes);

    final record = ScanRecord(
      id: timestamp.toString(),
      title: title ?? '扫描文档 $timestamp',
      imagePath: imageFile.path,
      extractedText: extractedText,
      createdAt: DateTime.now(),
      wordCount: extractedText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length,
    );

    // 保存元数据
    await _saveRecordMetadata(record);

    return record;
  }

  // 保存记录元数据
  static Future<void> _saveRecordMetadata(ScanRecord record) async {
    final directory = await getApplicationDocumentsDirectory();
    final metadataFile = File('${directory.path}/$_scansDir/records.json');
    
    List<Map<String, dynamic>> records = [];
    
    if (await metadataFile.exists()) {
      final existingData = jsonDecode(await metadataFile.readAsString());
      records = List<Map<String, dynamic>>.from(existingData);
    }

    records.add(record.toJson());
    
    await metadataFile.writeAsString(jsonEncode(records));
  }

  // 获取所有扫描记录
  static Future<List<ScanRecord>> getAllScans() async {
    final directory = await getApplicationDocumentsDirectory();
    final metadataFile = File('${directory.path}/$_scansDir/records.json');
    
    if (!await metadataFile.exists()) {
      return [];
    }
    
    final data = jsonDecode(await metadataFile.readAsString());
    final records = List<Map<String, dynamic>>.from(data);
    
    return records
        .map((json) => ScanRecord.fromJson(json))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // 获取单个扫描记录
  static Future<ScanRecord?> getScan(String id) async {
    final scans = await getAllScans();
    try {
      return scans.firstWhere((scan) => scan.id == id);
    } catch (e) {
      return null;
    }
  }

  // 删除扫描记录
  static Future<void> deleteScan(String id) async {
    final record = await getScan(id);
    if (record == null) return;

    // 删除图片文件
    final imageFile = File(record.imagePath);
    if (await imageFile.exists()) {
      await imageFile.delete();
    }

    // 更新元数据
    final directory = await getApplicationDocumentsDirectory();
    final metadataFile = File('${directory.path}/$_scansDir/records.json');
    
    final data = jsonDecode(await metadataFile.readAsString());
    final records = List<Map<String, dynamic>>.from(data);
    records.removeWhere((r) => r['id'] == id);
    
    await metadataFile.writeAsString(jsonEncode(records));
  }

  // 搜索扫描记录
  static Future<List<ScanRecord>> searchScans(String query) async {
    final scans = await getAllScans();
    final normalizedQuery = query.toLowerCase();
    
    return scans.where((scan) =>
      scan.title.toLowerCase().contains(normalizedQuery) ||
      scan.extractedText.toLowerCase().contains(normalizedQuery)
    ).toList();
  }
}

// 扫描记录模型
class ScanRecord {
  final String id;
  final String title;
  final String imagePath;
  final String extractedText;
  final DateTime createdAt;
  final int wordCount;

  ScanRecord({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.extractedText,
    required this.createdAt,
    required this.wordCount,
  });

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    return ScanRecord(
      id: json['id'] as String,
      title: json['title'] as String,
      imagePath: json['imagePath'] as String,
      extractedText: json['extractedText'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      wordCount: json['wordCount'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imagePath': imagePath,
      'extractedText': extractedText,
      'createdAt': createdAt.toIso8601String(),
      'wordCount': wordCount,
    };
  }
}
```

## 功能模块

### 1. 相机扫描模块
- 相机权限管理
- 相机预览与拍照
- 图像预览与编辑
- 前后摄像头切换

### 2. 图像处理模块
- 图像缩放与裁剪
- 灰度转换与二值化
- 对比度增强
- 噪声去除与增强

### 3. OCR识别模块
- 本地ML Kit识别
- Tesseract OCR识别
- 在线API识别
- 智能回退机制

### 4. 结果处理模块
- 文本清洗与格式化
- 识别结果优化
- 识别质量评估
- 文本后处理

### 5. 扫描管理模块
- 扫描记录保存
- 历史记录管理
- 扫描记录搜索
- 删除与清理

## 最佳实践

### 1. 性能优化
- 图像压缩处理，减少OCR识别时间
- 使用异步处理，避免UI卡顿
- 实现本地OCR，减少网络依赖
- 及时清理临时文件

### 2. 识别精度
- 支持多种OCR引擎，根据场景选择
- 实现图像预处理，提高识别率
- 添加识别结果验证机制
- 文本后处理修正常见错误

### 3. 用户体验
- 实时预览扫描区域
- 提供识别进度反馈
- 支持手动调整识别结果
- 显示识别置信度

### 4. 错误处理
- 处理相机权限失败
- 处理图像质量差的情况
- 处理OCR识别失败的情况
- 实现重试机制

## 集成指南

### 1. 依赖配置

```yaml
dependencies:
  camera: ^0.10.0
  image_picker: ^1.0.0
  flutter_tesseract_ocr: ^0.4.0
  google_mlkit_text_recognition: ^0.11.0
  image: ^4.0.0
  permission_handler: ^10.0.0
  path_provider: ^2.0.0
  http: ^0.13.5
```

### 2. 权限配置

#### Android (android/app/src/main/AndroidManifest.xml)

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" 
    android:maxSdkVersion="28" />
```

#### iOS (ios/Runner/Info.plist)

```xml
<key>NSCameraUsageDescription</key>
<string>需要访问相机来扫描文档</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>需要访问相册来选择图片</string>
```

### 3. 服务初始化

```dart
// 在main.dart中初始化
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化相机服务
  await CameraService.initializeCameras();
  
  // 初始化OCR服务
  await OcrService.performOcrWithMLKit(Uint8List(0));
  
  runApp(MyApp());
}
```

### 4. 测试建议

- 测试不同光照条件下的识别效果
- 测试不同字体和字号的识别效果
- 测试不同纸张质量的识别效果
- 测试识别速度和准确性的平衡

## 核心功能实现

### 1. 完整扫描流程

```dart
// 完整扫描流程
Future<ScanRecord?> scanDocument(BuildContext context) async {
  try {
    // 1. 请求权限
    final hasPermission = await CameraService.requestCameraPermission();
    if (!hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('需要相机权限才能扫描文档')),
      );
      return null;
    }

    // 2. 显示加载状态
    setState(() {
      isProcessing = true;
      processingProgress = 0.0;
    });

    // 3. 拍照
    final imageFile = await ImagePickerService.pickFromCamera();
    if (imageFile == null) {
      setState(() => isProcessing = false);
      return null;
    }

    // 4. 读取图像
    final imageBytes = await imageFile.readAsBytes();
    processingProgress = 0.3;
    setState(() {});

    // 5. 预处理图像
    final processedBytes = await ImageProcessingService.preprocessImage(imageBytes);
    processingProgress = 0.5;
    setState(() {});

    // 6. 执行OCR
    final extractedText = await OcrService.performSmartOcr(processedBytes);
    processingProgress = 0.8;
    setState(() {});

    // 7. 后处理文本
    final normalizedText = OcrService.postProcessText(extractedText);
    processingProgress = 1.0;
    setState(() {});

    // 8. 保存扫描记录
    final record = await ScanDocumentService.saveScan(
      imageBytes: processedBytes,
      extractedText: normalizedText,
    );

    setState(() => isProcessing = false);

    return record;
  } catch (e) {
    setState(() => isProcessing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('扫描失败: $e')),
    );
    return null;
  }
}
```

### 2. 相机预览页面

```dart
// 相机预览页面
class CameraPreviewPage extends StatefulWidget {
  @override
  _CameraPreviewPageState createState() => _CameraPreviewPageState();
}

class _CameraPreviewPageState extends State<CameraPreviewPage> {
  CameraController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    _controller = CameraService.createController();
    await CameraService.initializeController(_controller!);
    setState(() => _isInitialized = true);
  }

  @override
  void dispose() {
    if (_controller != null) {
      CameraService.disposeController(_controller!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('扫描文档')),
      body: Stack(
        children: [
          // 相机预览
          CameraPreview(_controller!),
          
          // 扫描框
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                margin: EdgeInsets.all(50),
              ),
            ),
          ),
          
          // 操作按钮
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // 从相册选择
                IconButton(
                  icon: Icon(Icons.photo_library, color: Colors.white),
                  onPressed: () async {
                    final image = await ImagePickerService.pickFromGallery();
                    if (image != null) {
                      _processSelectedImage(image.path);
                    }
                  },
                ),
                
                // 拍照按钮
                FloatingActionButton(
                  onPressed: () => _takePicture(),
                  child: Icon(Icons.camera),
                ),
                
                // 切换相机
                IconButton(
                  icon: Icon(Icons.switch_camera, color: Colors.white),
                  onPressed: () async {
                    await CameraService.switchCamera(_controller!);
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _takePicture() async {
    try {
      final image = await CameraService.takePicture(_controller!);
      await _processSelectedImage(image.path);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('拍照失败: $e')),
      );
    }
  }

  Future<void> _processSelectedImage(String imagePath) async {
    final bytes = await File(imagePath).readAsBytes();
    final processedBytes = await ImageProcessingService.preprocessImage(bytes);
    final text = await OcrService.performSmartOcr(processedBytes);
    final normalizedText = OcrService.postProcessText(text);
    
    // 导航到结果页面
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScanResultPage(
          imageBytes: processedBytes,
          extractedText: normalizedText,
        ),
      ),
    );
  }
}
```

### 3. 扫描结果页面

```dart
// 扫描结果页面
class ScanResultPage extends StatelessWidget {
  final Uint8List imageBytes;
  final String extractedText;

  const ScanResultPage({
    Key? key,
    required this.imageBytes,
    required this.extractedText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('扫描结果'),
        actions: [
          IconButton(
            icon: Icon(Icons.copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: extractedText));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('已复制到剪贴板')),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.save),
            onPressed: () => _saveScan(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 扫描图片
            Card(
              child: Image.memory(imageBytes),
            ),
            SizedBox(height: 16),
            
            // 统计信息
            Row(
              children: [
                Chip(label: Text('字数: ${extractedText.length}')),
                SizedBox(width: 8),
                Chip(
                  label: Text(
                    '单词: ${extractedText.split(RegExp(r"\\s+")).where((w) => w.isNotEmpty).length}',
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            // 提取的文本
            Text(
              '提取的文本',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(extractedText),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveScan(BuildContext context) async {
    try {
      final record = await ScanDocumentService.saveScan(
        imageBytes: imageBytes,
        extractedText: extractedText,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已保存扫描记录')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('保存失败: $e')),
      );
    }
  }
}
```

### 4. 历史记录页面

```dart
// 历史记录页面
class ScanHistoryPage extends StatefulWidget {
  @override
  _ScanHistoryPageState createState() => _ScanHistoryPageState();
}

class _ScanHistoryPageState extends State<ScanHistoryPage> {
  List<ScanRecord> _scans = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadScans();
  }

  Future<void> _loadScans() async {
    final scans = await ScanDocumentService.getAllScans();
    setState(() {
      _scans = scans;
      _isLoading = false;
    });
  }

  List<ScanRecord> _getFilteredScans() {
    if (_searchQuery.isEmpty) return _scans;
    return _scans.where((scan) =>
      scan.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      scan.extractedText.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  Future<void> _deleteScan(String id) async {
    await ScanDocumentService.deleteScan(id);
    await _loadScans();
  }

  @override
  Widget build(BuildContext context) {
    final filteredScans = _getFilteredScans();

    return Scaffold(
      appBar: AppBar(
        title: Text('扫描历史'),
      ),
      body: Column(
        children: [
          // 搜索栏
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: '搜索扫描记录',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          
          // 统计信息
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('共 ${_scans.length} 条扫描记录'),
          ),
          
          // 扫描列表
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : filteredScans.isEmpty
                    ? Center(child: Text('暂无扫描记录'))
                    : ListView.builder(
                        itemCount: filteredScans.length,
                        itemBuilder: (context, index) {
                          final scan = filteredScans[index];
                          return ListTile(
                            title: Text(scan.title),
                            subtitle: Text(
                              '${scan.wordCount}个单词 · ${_formatDate(scan.createdAt)}',
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.delete),
                              onPressed: () => _deleteScan(scan.id),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ScanDetailPage(scanId: scan.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
```
