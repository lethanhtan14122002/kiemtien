import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() {
  // Khởi tạo Google Mobile Ads SDK
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quảng Cáo Tặng Thưởng',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MyHomePage(),
      debugShowCheckedModeBanner: false, // Ẩn dòng chữ debug
    );
  }
}

class MyHomePage extends StatefulWidget {
  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Khai báo các biến quảng cáo
  late RewardedAd _rewardedAd;
  bool _isRewardedAdReady = false;

  final String rewardedAdUnitId =
      'ca-app-pub-9845708085342386/5703383627'; // Thay bằng Ad Unit ID của quảng cáo thưởng

  @override
  void initState() {
    super.initState();
    // Tải quảng cáo thưởng khi widget được khởi tạo
    _loadRewardedAd();
  }

  // Tải quảng cáo thưởng
  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          setState(() {
            _rewardedAd = ad;
            _isRewardedAdReady = true;
          });
        },
        onAdFailedToLoad: (LoadAdError error) {
          print('Failed to load rewarded ad: $error');
        },
      ),
    );
  }

  // Hiển thị quảng cáo thưởng khi người dùng tương tác
  void _showRewardedAd(String adType) {
    if (_isRewardedAdReady) {
      _rewardedAd.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          _showAdMessage(adType);
        },
      );
      _rewardedAd.dispose();
      _loadRewardedAd(); // Tải lại quảng cáo thưởng sau khi đã xem xong
    } else {
      print('Quảng cáo chưa sẵn sàng');
    }
  }

  // Hiển thị thông báo khi quảng cáo đã hoàn thành
  void _showAdMessage(String adType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Quảng Cáo $adType'),
        content: Text('Quảng cáo đã hoàn thành. Nhận thưởng của bạn!'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Giải phóng tài nguyên quảng cáo
    if (_isRewardedAdReady) {
      _rewardedAd.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Quảng Cáo Tặng Thưởng')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            _showRewardedAd('Xen Kẽ nhận thưởng');
          },
          child: Text('Xem Quảng Cáo'),
        ),
      ),
    );
  }
}
