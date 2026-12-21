import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

const testPublisher = 'ca-app-pub-3940256099942544/';
int _saves = 0;
InterstitialAd? _ready;
void afterSave() {
  _saves++;
  if (_saves % 3 == 1 && _ready == null) {
    InterstitialAd.load(
        adUnitId: '${testPublisher}1033173712',
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
            onAdLoaded: (ad) => _ready = ad, onAdFailedToLoad: (_) {}));
  }
  if (_saves % 3 != 0) return;
  final ad = _ready;
  _ready = null;
  ad?.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) => a.dispose(),
      onAdFailedToShowFullScreenContent: (a, _) => a.dispose());
  ad?.show();
}

class TestBanner extends StatefulWidget {
  const TestBanner({super.key});
  @override
  State<TestBanner> createState() => _BannerState();
}

class _BannerState extends State<TestBanner> {
  late final BannerAd ad;
  bool ready = false;
  @override
  void initState() {
    super.initState();
    ad = BannerAd(
        size: AdSize.banner,
        adUnitId: '${testPublisher}6300978111',
        request: const AdRequest(),
        listener: BannerAdListener(onAdLoaded: (_) {
          if (mounted) setState(() => ready = true);
        }))
      ..load();
  }

  @override
  void dispose() {
    ad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ready
      ? SafeArea(
          child: Center(
              heightFactor: 1,
              child: SizedBox(width: 320, height: 50, child: AdWidget(ad: ad))))
      : const SizedBox.shrink();
}
