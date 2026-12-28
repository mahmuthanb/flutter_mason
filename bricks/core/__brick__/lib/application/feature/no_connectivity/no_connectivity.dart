import 'package:material_ui/material_ui.dart';
import 'package:{{name.snakeCase()}}/core/res/colors.gen.dart';
import 'package:{{name.snakeCase()}}/core/res/icons.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/l10n.dart';

class NoConnectivityPage extends StatelessWidget {
  const NoConnectivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white.withValues(alpha: 0.9),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Expanded(
              child: FittedBox(
                  child: Icon(AppIcons.noConnectivity,
                      color: AppColors.primarySwatch)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Text(
                    context.l10n.noConnectionTitle,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    context.l10n.noConnectionMessage,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
