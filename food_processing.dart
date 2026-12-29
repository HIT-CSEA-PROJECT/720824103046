
import 'dart:async';
import 'dart:html' as html;

Future<List<Map<String, dynamic>>> processFoodMenu(
  List<Map<String, dynamic>> foods,
) async {
  final worker = html.Worker('food_worker.js');
  final completer = Completer<List<Map<String, dynamic>>>();

  worker.onMessage.listen((event) {
    final result = List<Map<String, dynamic>>.from(
      (event.data as List).map(
        (item) => Map<String, dynamic>.from(item as Map),
      ),
    );

    completer.complete(result);
    worker.terminate();
  });

  worker.onError.listen((event) {
    if (!completer.isCompleted) {
      completer.completeError('Food processing failed');
    }
    worker.terminate();
  });

  worker.postMessage(foods);

  return completer.future;
}

