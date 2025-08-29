// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:webview_flutter/webview_flutter.dart';

// class InstagramReelWidget extends StatefulWidget {
//   final String reelUrl;

//   const InstagramReelWidget({Key? key, required this.reelUrl})
//     : super(key: key);

//   @override
//   State<InstagramReelWidget> createState() => _InstagramReelWidgetState();
// }

// class _InstagramReelWidgetState extends State<InstagramReelWidget> {
//   late final WebViewController _controller;
//   bool _hasError = false;

//   @override
//   void initState() {
//     super.initState();

//     final cleanUrl = widget.reelUrl.replaceAll(RegExp(r'[\?\/]+$'), '');

//     _controller =
//         WebViewController()
//           ..setJavaScriptMode(JavaScriptMode.unrestricted)
//           ..setNavigationDelegate(
//             NavigationDelegate(
//               onWebResourceError: (error) {
//                 setState(() {
//                   _hasError = true;
//                 });
//               },
//             ),
//           )
//           ..loadRequest(Uri.parse('$cleanUrl/embed'));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 400,
//       margin: const EdgeInsets.symmetric(vertical: 10),
//       child:
//           _hasError
//               ? _buildFallbackUI()
//               : WebViewWidget(controller: _controller),
//     );
//   }

//   Widget _buildFallbackUI() {
//     return GestureDetector(
//       onTap: () async {
//         final uri = Uri.parse(widget.reelUrl);
//         if (await canLaunchUrl(uri)) {
//           await launchUrl(uri, mode: LaunchMode.externalApplication);
//         }
//       },
//       child: Container(
//         height: 500,
//         decoration: BoxDecoration(
//           color: Colors.black12,
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: const Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.broken_image, size: 60, color: Colors.grey),
//               SizedBox(height: 10),
//               Text(
//                 'Failed to load reel\nTap to view in Instagram',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: Colors.black54),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
