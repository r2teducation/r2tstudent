import 'package:flutter/material.dart';
import 'package:r2tinstitute/devinprogresswidget.dart';
import 'package:r2tinstitute/login.dart';

/// ---------------------------------------------------------------------------
/// APP ENTRY (ADMIN HOME)
/// ---------------------------------------------------------------------------

class HomeWidget extends StatelessWidget {
  const HomeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'R2T Student',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
      ),
      home: const _HomePage(),
    );
  }
}

/// ---------------------------------------------------------------------------
/// HOME PAGE
/// ---------------------------------------------------------------------------

class _HomePage extends StatefulWidget {
  const _HomePage();

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  final _NavOverlayState _navState = _NavOverlayState();
  final GlobalKey<_TopNavBarState> _topNavKey =
      GlobalKey<_TopNavBarState>();

  String _route = 'admin_request';

  final Map<String, Widget> _routes = {
    'admin_request': const DevInProgressWidget(),
    'student': const DevInProgressWidget(),
    'session': const DevInProgressWidget(),
    'notifications': const DevInProgressWidget(),
  };

  void _navigate(String route) {
    if (!_routes.containsKey(route)) return;
    setState(() => _route = route);
  }

  void _logout(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginWidget()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _TopNavBar(
                  key: _topNavKey,
                  currentRoute: _route,
                  onNavigate: _navigate,
                  onLogout: () => _logout(context),
                  overlay: _navState,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _routes[_route]!,
                  ),
                ),
              ],
            ),

            /// 🔽 SUB MENU OVERLAY
            if (_navState.showSubTabs)
              Positioned(
                top: 56,
                left: _navState.left,
                child: _SubTabsPanel(
                  width: _navState.width,
                  items: _navState.items,
                  onSelect: (route) {
                    _navigate(route);
                    _navState.close();
                    _topNavKey.currentState?.clearActiveTab();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// NAV OVERLAY STATE
/// ---------------------------------------------------------------------------

class _NavOverlayState {
  bool showSubTabs = false;
  double left = 0;
  double width = 0;
  List<_SubTab> items = [];

  VoidCallback? _notify;

  void bind(VoidCallback notify) => _notify = notify;

  void open(double l, double w, List<_SubTab> i) {
    left = l;
    width = w;
    items = i;
    showSubTabs = true;
    _notify?.call();
  }

  void close() {
    showSubTabs = false;
    _notify?.call();
  }
}

/// ---------------------------------------------------------------------------
/// TOP NAV BAR
/// ---------------------------------------------------------------------------

class _TopNavBar extends StatefulWidget {
  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final VoidCallback onLogout;
  final _NavOverlayState overlay;

  const _TopNavBar({
    super.key,
    required this.currentRoute,
    required this.onNavigate,
    required this.onLogout,
    required this.overlay,
  });

  @override
  State<_TopNavBar> createState() => _TopNavBarState();
}

class _TopNavBarState extends State<_TopNavBar> {
  int _activeTab = -1;

  late final List<_MainTab> _tabs = const [
    _MainTab('Admin', [
      _SubTab('Request', 'admin_request'),
    ]),
    _MainTab('Student', [
      _SubTab('Student', 'student'),
    ]),
    _MainTab('Session', [
      _SubTab('Session', 'session'),
    ]),
    _MainTab('Notifications', [
      _SubTab('Notifications', 'notifications'),
    ]),
  ];

  late final List<GlobalKey> _tabKeys =
      List.generate(_tabs.length, (_) => GlobalKey());

  void clearActiveTab() {
    setState(() => _activeTab = -1);
  }

  void _openTab(int index) {
    // Toggle behavior exactly like reference widget
    if (_activeTab == index && widget.overlay.showSubTabs) {
      widget.overlay.close();
      clearActiveTab();
      return;
    }

    final box =
        _tabKeys[index].currentContext!.findRenderObject() as RenderBox;
    final offset = box.localToGlobal(Offset.zero);

    widget.overlay.open(offset.dx, box.size.width, _tabs[index].subs);
    setState(() => _activeTab = index);
  }

  @override
  Widget build(BuildContext context) {
    widget.overlay.bind(() {
      if (mounted) setState(() {});
    });

    return Container(
      height: 56,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const Text(
            'R2T ADMIN',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Row(
              children: List.generate(
                _tabs.length,
                (i) => Expanded(
                  child: InkWell(
                    key: _tabKeys[i],
                    onTap: () => _openTab(i),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _tabs[i].label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _icon(Icons.power_settings_new, widget.onLogout),
        ],
      ),
    );
  }

  Widget _icon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 22, color: Colors.white),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// SUB TABS PANEL (UNCHANGED LOOK & FEEL)
/// ---------------------------------------------------------------------------

class _SubTabsPanel extends StatelessWidget {
  final double width;
  final List<_SubTab> items;
  final ValueChanged<String> onSelect;

  const _SubTabsPanel({
    required this.width,
    required this.items,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
          border: Border.all(color: const Color(0xFF1F2933)),
        ),
        child: Column(
          children: items.map((item) {
            return InkWell(
              onTap: () => onSelect(item.route),
              child: SizedBox(
                height: 40,
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// MODELS
/// ---------------------------------------------------------------------------

class _MainTab {
  final String label;
  final List<_SubTab> subs;
  const _MainTab(this.label, this.subs);
}

class _SubTab {
  final String label;
  final String route;
  const _SubTab(this.label, this.route);
}