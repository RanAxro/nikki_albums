
import "../../domain/state.dart";
import "../../domain/window_controller.dart";
import "package:nikki_albums/base/app_state.dart";
import "package:nikki_albums/modules/game/presentation/game_selector.dart";
import "package:nikki_albums/gen/rust/config/game.dart";
import "package:nikki_albums/gen/app_icons.dart";
import "package:nikki_albums/utils/extension.dart";

import "package:flutter/widgets.dart";

import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:forui/forui.dart";
import "package:window_manager/window_manager.dart";


const double titleBarHeight = 46;
const double titleBarButtonHeight = 36;

class WindowsTitleBar extends ConsumerWidget{
  final bool logo;
  final bool topButton;
  final List<Widget>? prefix;
  final List<Widget>? suffix;

  const WindowsTitleBar({
    super.key,
    this.logo = true,
    this.topButton = true,
    this.prefix,
    this.suffix,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref){
    return SizedBox(
      height: titleBarHeight,
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: DragToMoveArea(
              child: SizedBox(),
            ),
          ),

          Row(
            children: <Widget>[
              if(logo)
                IgnorePointer(
                  ignoring: true,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    width: 50,
                    height: titleBarHeight,
                    child: Image.asset("assets/logo/nikkialbums.webp"),
                  ),
                ),

              ...?prefix,

              const Expanded(child: SizedBox()),

              ...?suffix,

              if(topButton)
                const TopWindowButton(),

              WindowControlsButton(
                onPress: (){
                  minimize();
                },
                child: const SizedBox(
                  width: titleBarHeight + 10,
                  height: titleBarHeight,
                  child: Icon(AppIcons.minimize, size: 16),
                ),
              ),
              WindowControlsButton(
                onPress: (){
                  maximizeOrRestore();
                },
                child: const SizedBox(
                  width: titleBarHeight + 10,
                  height: titleBarHeight,
                  child: Icon(AppIcons.maximizeOrRestore, size: 16),
                ),
              ),
              WindowControlsButton(
                isDestructive: true,
                onPress: () {},
                child: const SizedBox(
                  width: titleBarHeight + 10,
                  height: titleBarHeight,
                  child: Icon(AppIcons.cross, size: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WindowsClientArea extends StatelessWidget{
  final bool logo;
  final bool topButton;
  final List<Widget>? prefix;
  final List<Widget>? suffix;
  final Widget child;

  const WindowsClientArea({
    super.key,
    this.logo = true,
    this.topButton = true,
    this.prefix,
    this.suffix,
    required this.child,
  });

  @override
  Widget build(BuildContext context){
    return Column(
      children: <Widget>[
        Builder(
          builder: (BuildContext context){
            return ColoredBox(
              color: context.theme.colors.muted,
              child: WindowsTitleBar(
                logo: logo,
                topButton: topButton,
                prefix: prefix,
                suffix: suffix,
              ),
            );
          },
        ),
        Expanded(child: child),
      ],
    );
  }
}

class TopWindowButton extends ConsumerWidget{
  const TopWindowButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref){
    final bool state = ref.watch(topWindowProvider);

    return SizedBox(
      width: titleBarButtonHeight,
      height: titleBarButtonHeight,
      child: FTooltip(
        tipBuilder: (BuildContext context, FTooltipController controller){
          return Text(state ? "取消置顶窗口" : "置顶窗口");
        },
        child: FButton(
          selected: state,
          variant: FButtonVariant.secondary,
          onPress: () async{
            await top(!state);
            ref.read(topWindowProvider.notifier).toggle();
          },
          child: const Icon(AppIcons.top, size: 16),
        ),
      ),
    );
  }
}

class WindowControlsButton extends StatelessWidget{
  final void Function()? onPress;
  final bool isDestructive;
  final Widget child;

  const WindowControlsButton({
    super.key,
    this.onPress,
    this.isDestructive = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context){
    return FTappable(
      style: const FTappableStyleDelta.delta(
        pressedEnterDuration: Duration(milliseconds: 0),
        pressedExitDuration: Duration(milliseconds: 0),
        motion: FTappableMotion.none,
      ),
      builder: (context, states, child){
        Color? color;

        if(states.contains(FTappableVariant.hovered) || states.contains(FTappableVariant.pressed)){
          if(isDestructive){
            color = context.theme.colors.destructive;
          }else{
            color = context.theme.colors.barrier;
          }
          if(!states.contains(FTappableVariant.pressed)){
            color = color.withValues(alpha: color.a * 0.5);
          }
        }

        return Container(
          color: color,
          child: child,
        );
      },
      onPress: onPress,
      child: child,
    );
  }
}



class GameSelectorButton extends ConsumerWidget{
  final FPopoverController controller;
  final Widget missing;

  const GameSelectorButton({
    super.key,
    required this.controller,
    required this.missing,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref){
    final DeviceGameSession? deviceGameSession = ref.watch(appStateProvider.select((p) => p.selectedDeviceGame));

    final Widget missing = FButton(
      variant: .outline,
      size: .sm,
      mainAxisSize: .min,
      onPress: controller.toggle,
      child: this.missing,
    );

    if(deviceGameSession == null){
      return missing;
    }

    return GameSelectorButtonBuilder(
      deviceGameSession: deviceGameSession,
      missingPlugin: missing,
      builder: (Widget? image, Widget text, Widget? child){
        return SizedBox(
          height: titleBarButtonHeight,
          child: FButton(
            variant: .outline,
            size: .sm,
            mainAxisSize: .min,
            onPress: controller.toggle,
            child: Row(
              spacing: 4,
              children: <Widget>[
                ?image.let((Widget widget){
                  return ClipRRect(
                    borderRadius: const .all(.circular(4)),
                    child: widget,
                  );
                }),
                text,
              ],
            ),
          ),
        );
      },
    );
  }
}
