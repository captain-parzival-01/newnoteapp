import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.sizeOf(context);

    return Scaffold(
      // We wrap the entire body in a Listener to catch mouse wheel events
      body: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
        ),
        child: Listener(
          onPointerSignal: (pointerSignal) {
            if (pointerSignal is PointerScrollEvent) {
              // If the delta is 0, do nothing
              if (pointerSignal.scrollDelta.dy == 0) return;

              // Calculate new target
              double newOffset =
                  _controller.offset + pointerSignal.scrollDelta.dy;
              newOffset = newOffset.clamp(
                0.0,
                _controller.position.maxScrollExtent,
              );

              // FIX: Use a very short duration and a 'Linear' or 'Decelerate' curve
              // This stops the "fighting" between the wheel ticks and the engine
              _controller.animateTo(
                newOffset,
                duration: const Duration(
                  milliseconds: 100,
                ), // Shorter = less jitter
                curve: Curves.decelerate,
              );
            }
          },
          child: screenSize.width >= 600
              ? landscapeListView()
              : portraitListView(),
        ),
      ),
    );
  }

  Widget portraitListView() {
    return CustomScrollView(
      controller: _controller,
      // BouncingScrollPhysics is best for preventing the "hard stop" jitter
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: <Widget>[
        const SliverAppBar(
          pinned: true,
          expandedHeight: 120,
          flexibleSpace: FlexibleSpaceBar(title: Text("Portrait List")),
          backgroundColor: Colors.blueGrey,
        ),
        SliverList.builder(
          itemBuilder: (context, index) =>
              ListTile(title: Text('Item #${index + 1}')),
          itemCount: 50,
        ),
      ],
    );
  }

  Widget landscapeListView() {
    return CustomScrollView(
    controller: _controller,
    // BouncingScrollPhysics is best for preventing the "hard stop" jitter
    physics: const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
      slivers: <Widget>[
        const SliverAppBar(
          pinned: true,
          expandedHeight: 120,
          flexibleSpace: FlexibleSpaceBar(title: Text("Landscape Grid")),
          backgroundColor: Colors.blueGrey,
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Your 2 columns
              mainAxisSpacing: 12.0,
              crossAxisSpacing: 12.0,
              childAspectRatio: 3.5, // Keeps items from being too tall
            ),
            itemBuilder: (context, index) => Card(
              elevation: 2,
              color: Colors.blueGrey[50],
              child: Center(child: Text('Grid Item #${index + 1}')),
            ),
            itemCount: 50,
          ),
        ),
      ],
    );
  }
}
