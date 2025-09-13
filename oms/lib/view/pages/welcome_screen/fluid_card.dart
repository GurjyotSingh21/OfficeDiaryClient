import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/scheduler.dart';
import 'package:oms/themes/theme.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FluidCard extends StatefulWidget {
  final String color;
  final Color altColor;
  final String title;
  final String subtitle;
  final bool login;
  final int step;

  const FluidCard({
    super.key,
    required this.color,
    this.title = "",
    required this.subtitle,
    required this.altColor,
    required this.step,
    this.login = false,
  });

  @override
  State<FluidCard> createState() => _FluidCardState();
}

class _FluidCardState extends State<FluidCard> {
  late Ticker _ticker;

  @override
  void initState() {
    _ticker = Ticker((d) {
      setState(() {});
    })..start();
    super.initState();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      left: false,
      right: false,
      child: LayoutBuilder(
        builder: (_, constraints) {
          var time = DateTime.now().millisecondsSinceEpoch / 2000;
          var scaleX = 1.2 + sin(time) * .05;
          var scaleY = 1.2 + cos(time) * .07;
          var offsetY = 20 + cos(time) * 20;
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          return Stack(
            alignment: Alignment.center,
            fit: StackFit.expand,
            children: <Widget>[
              Transform.translate(
                offset: Offset(
                  -(scaleX - 1) / 2 * width,
                  -(scaleY - 1) / 2 * height + offsetY,
                ),
                child: Transform(
                  transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
                  child: Image.asset(
                    'images/Bg-${widget.color}.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                alignment: Alignment.center,
                child: Column(
                  children: <Widget>[
                    // Top section with logo and skip button
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Image.asset(
                            'assets/logos/primedesk_logo.png',
                            height: 40,
                          ),
                          if (!widget.login) ...[
                            TextButton(
                              onPressed: () async {
                                final storage = const FlutterSecureStorage();
                                await storage.write(
                                  key: 'seen_onboarding',
                                  value: 'true',
                                );
                                // if (!context.mounted) {
                                //   return;
                                // }
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LoginScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                "Skip",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Lexend',
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Main content
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: 0,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment
                                    .stretch, // Stretch content horizontally
                                children: <Widget>[
                                  Expanded(
                                    flex: 3,
                                    child: Image.asset(
                                      'images/Illustration-${widget.color}.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  // Bottom card content
                                  Flexible(
                                    flex: 2,
                                    child: Card(
                                      margin: EdgeInsetsGeometry.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(69),
                                          topRight: Radius.circular(69),
                                          bottomLeft: Radius.zero,
                                          bottomRight: Radius.zero,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 30,
                                          horizontal: 16,
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: <Widget>[
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                  widget.title,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    height: 1.2,
                                                    fontSize: 30.0,
                                                    fontFamily: 'MarcellusSC',
                                                    fontWeight: FontWeight.bold,
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.onSurface,
                                                  ),
                                                ),
                                                SizedBox(height: 16),
                                                Text(
                                                  widget.subtitle,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 14.0,
                                                    fontWeight: FontWeight.w300,
                                                    fontFamily: 'Lexend',
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.onSurface,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                if (widget.step != 3) ...[
                                                  Text(
                                                    'Step ${widget.step} of 3',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 14.0,
                                                      color: Theme.of(
                                                        context,
                                                      ).colorScheme.onSurface,
                                                    ),
                                                  ),
                                                  SizedBox(height: 8),
                                                  SizedBox(
                                                    height: 14,
                                                    child: Image.asset(
                                                      'images/Slider-${widget.color}.png',
                                                    ),
                                                  ),
                                                ],
                                                SizedBox(height: 24),
                                                if (!widget.login)
                                                  Text(
                                                    'Swipe →',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 16.0,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                if (widget.login) ...[
                                                  SizedBox(
                                                    width: double.infinity,
                                                    child: ElevatedButton(
                                                      onPressed: () async {
                                                        final storage =
                                                            const FlutterSecureStorage();
                                                        await storage.write(
                                                          key:
                                                              'seen_onboarding',
                                                          value: 'true',
                                                        );
                                                        // if (!context.mounted) {
                                                        //   return;
                                                        // }
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (context) =>
                                                                LoginScreen(),
                                                          ),
                                                        );
                                                      },
                                                      style: ElevatedButton.styleFrom(
                                                        elevation: 3,
                                                        backgroundColor:
                                                            AppTheme
                                                                .primaryColor,
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              vertical: 12.0,
                                                            ),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                16,
                                                              ),
                                                        ),
                                                      ),
                                                      child: const Text(
                                                        'Let\'s go',
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight.normal,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
