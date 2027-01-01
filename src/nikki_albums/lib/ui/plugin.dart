
import "package:nikki_albums/base/app_state.dart";
import "package:nikki_albums/modules/plugin/plugin.dart";

import "package:flutter/widgets.dart";
import "dart:io";
import "dart:typed_data";

import "package:forui/forui.dart";
import "package:easy_localization/easy_localization.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:path_provider/path_provider.dart";
import "package:path/path.dart" as p;


Future<void> scanPlugin(WidgetRef ref) async{
  final String path = p.join((await getApplicationDocumentsDirectory()).path, "Nikki Albums", "Plugins");
  final Directory dir = Directory(path);
  final manager = ref.read(pluginManagerProvider);
  await for(final entity in dir.list()){
    final Plugin plugin = Plugin(PluginSource.fs(entity));
    manager.set(plugin, true);
  }
  await manager.reload();
}

class PluginPage extends ConsumerWidget{
  const PluginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref){
    return FResizable(
      axis: Axis.horizontal,
      divider: FResizableDivider.divider,
      children: [
        FResizableRegion.fixed(
          extent: 300,
          minExtent: 100,
          builder: (context, data, child) => child!,
          child: PluginStore(),
        ),
        FResizableRegion.flex(
          builder: (context, data, child) => child!,
          child: PluginManagementList(),
        ),
      ],
    );
  }
}

class PluginData{
  final Plugin plugin;
  final PluginInfo info;
  final Uint8List? iconBytes;

  const PluginData({
    required this.plugin,
    required this.info,
    this.iconBytes,
  });

  String getName(BuildContext context){
    final String locale = context.locale.toLanguageTag();
    final Map<String, String> nameMap = info.name;
    return nameMap[locale] ?? nameMap["en-US"] ?? "Plugin Name";
  }
}

class PluginManagementList extends ConsumerStatefulWidget{
  const PluginManagementList({super.key});

  @override
  ConsumerState<PluginManagementList> createState() => _PluginManagementListState();
}

class _PluginManagementListState extends ConsumerState<PluginManagementList>{
  Future<PluginData> getPluginData(Plugin plugin) async{
    final PluginReader reader = await plugin.getReader();
    final PluginInfo info = await reader.readInfo();
    Uint8List? iconBytes;
    if(info.icon != null){
      iconBytes = await reader.readFile(info.icon!);
    }
    return PluginData(plugin: plugin, info: info, iconBytes: iconBytes);
  }

  Stream<List<PluginData>> getPluginDataStream(Iterable<Plugin> plugins) async*{
    final List<PluginData> data = [];
    for(final Plugin plugin in plugins){
      try{
        final PluginData singleData = await getPluginData(plugin);
        data.add(singleData);
        yield data;
      }catch(_){
        continue;
      }
    }
  }

  @override
  void initState(){
    super.initState();
  }

  @override
  Widget build(BuildContext context){
    final Map<Plugin, bool> plugins = ref.watch(appStateProvider.select((s) => s.pluginState));

    final theme = context.theme;
    return StreamBuilder(
      stream: getPluginDataStream(plugins.keys),
      builder: (BuildContext context, AsyncSnapshot<List<PluginData>> snapshot){
        // 1. 处理加载中状态
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: FCircularProgress());
        }
        // 2. 处理错误状态
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final pluginDataList = snapshot.data ?? [];

        return ListView.separated(
          padding: const EdgeInsets.all(8),
          itemCount: pluginDataList.length,
          separatorBuilder: (context, index){
            return const SizedBox(height: 6);
          },
          itemBuilder: (BuildContext context, int index){
            final PluginData data = pluginDataList[index];
            return FCard(
              child: Padding(
                padding: const .fromLTRB(16, 12, 16, 16),
                child: Row(
                  spacing: 10,
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    if(data.iconBytes != null)
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: Image.memory(data.iconBytes!, width: 40, height: 40),
                      ),
                    Flexible(
                      fit: FlexFit.tight,
                      child: Column(
                        spacing: 4,
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            data.getName(context),
                            style: theme.typography.body.md.copyWith(
                              fontWeight: .w500,
                              color: theme.colors.foreground,
                              height: 1.5,
                            ),
                          ),
                          // Text(
                          //   data.info.uuid,
                          //   style: theme.typography.body.md.copyWith(
                          //     fontWeight: .w500,
                          //     color: theme.colors.foreground,
                          //     height: 1.5,
                          //   ),
                          // ),
                          Text(
                            data.plugin.toString(),
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                          Row(
                            children: [
                              for(final platform in data.info.platforms)
                                FBadge(
                                  variant: .secondary,
                                  child: Text(platform.toString()),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    FormField(
                      initialValue: plugins[data.plugin],
                      onSaved: (value){
                        // Save values somewhere.
                      },
                      validator: (value) => null, // No validation required.
                      builder: (state) => FSwitch(
                        value: state.value ?? false,
                        onChange: (value){
                          state.didChange(value);
                          ref.read(pluginManagerProvider).set(data.plugin, value);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}


class PluginStore extends ConsumerWidget{
  const PluginStore({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref){
    return Text("插件商城");
  }
}