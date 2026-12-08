import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_exception.dart';
import 'empty_view.dart';
import 'error_view.dart';

/// 统一处理加载 / 成功 / 空 / 失败四态。
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.builder,
    this.isEmpty,
    this.emptyBuilder,
    this.onRetry,
    this.loadingLabel,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final bool Function(T data)? isEmpty;
  final WidgetBuilder? emptyBuilder;
  final VoidCallback? onRetry;
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (data) {
        final empty = isEmpty?.call(data) ?? false;
        if (empty) {
          return emptyBuilder?.call(context) ?? const EmptyView();
        }
        return builder(data);
      },
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (loadingLabel != null) ...[
              const SizedBox(height: 12),
              Text(loadingLabel!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
      error: (error, stackTrace) => ErrorView(
        message: error is AppException ? error.userMessage : '加载失败，请稍后重试',
        onRetry: onRetry,
      ),
    );
  }
}
