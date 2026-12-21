import '../ads.dart';
import 'settings.dart';
import 'package:material_ui/material_ui.dart';

import '../calculator/fence_calculator.dart';
import '../database/database_helper.dart';
import '../models/project.dart';
import 'project_form_screen.dart';
import 'results_screen.dart';

/// Home: the list of saved projects.
///
/// Tap a project to see its results. Long-press / menu buttons offer
/// Edit, Duplicate and Delete (delete asks for confirmation).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<FenceProject> _projects = <FenceProject>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<FenceProject> projects = await DatabaseHelper.instance.getAll();
    if (!mounted) return;
    setState(() {
      _projects = projects;
      _loading = false;
    });
  }

  String search = '', sort = 'Date';
  Future<void> _openNew() async {
    final defaults = await DatabaseHelper.instance.defaults();
    if (!mounted) return;
    await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ProjectFormScreen(existing: defaults),
      ),
    );
    await _load();
  }

  Future<void> _openProject(FenceProject project) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ResultsScreen(project: project),
      ),
    );
    await _load();
  }

  Future<void> _editProject(FenceProject project) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ProjectFormScreen(existing: project),
      ),
    );
    await _load();
  }

  Future<void> _duplicateProject(FenceProject project) async {
    await DatabaseHelper.instance.duplicate(project);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied "${project.name}"')),
    );
  }

  Future<void> _deleteProject(FenceProject project) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete project?'),
        content: Text('Delete "${project.name}"? This cannot be undone.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && project.id != null) {
      await DatabaseHelper.instance.delete(project.id!);
      await _load();
    }
  }

  Future<void> rename(FenceProject p) async {
    var name = p.name;
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Rename project'),
                content: TextFormField(
                    initialValue: name, onChanged: (v) => name = v.trim()),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Rename'))
                ]));
    if (ok == true && name.isNotEmpty) {
      await DatabaseHelper.instance.save(p.copyWith(name: name));
      await _load();
    }
  }

  String _subtitle(FenceProject project) {
    try {
      final FenceCalculation result = project.estimate();
      final String cost =
          result.hasPrices ? ' • ${project.money(result.totalCost)}' : '';
      return '${project.fenceType} • '
          '${project.length.toStringAsFixed(0)} ${project.unitLabel}'
          ' • ${result.totalPosts} posts$cost';
    } catch (_) {
      return project.fenceType;
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown =
        _projects.where((p) => p.name.toLowerCase().contains(search)).toList();
    if (sort == 'Name') {
      shown
          .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    if (sort == 'Cost') {
      shown.sort(
          (a, b) => b.estimate().totalCost.compareTo(a.estimate().totalCost));
    }
    return Scaffold(
      bottomNavigationBar: const TestBanner(),
      appBar: AppBar(
        actions: [
          IconButton(
              tooltip: 'Settings',
              onPressed: () => settings(context),
              icon: const Icon(Icons.settings))
        ],
        bottom: PreferredSize(
            preferredSize: const Size.fromHeight(68),
            child: Container(
                color: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(children: [
                  Expanded(
                      child: TextField(
                          decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.search),
                              hintText: 'Search projects'),
                          onChanged: (v) =>
                              setState(() => search = v.toLowerCase()))),
                  DropdownButton(
                      value: sort,
                      items: [
                        for (final x in ['Date', 'Name', 'Cost'])
                          DropdownMenuItem(value: x, child: Text(x))
                      ],
                      onChanged: (v) => setState(() => sort = v!))
                ]))),
        title: const Text('Fence Calculator & Estimator'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _projects.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No projects yet — tap New Project',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (BuildContext context, int index) {
                    final FenceProject project = shown[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(project.name),
                        subtitle: Text(
                            '${_subtitle(project)}\n${project.updatedAt.toString().split(" ").first}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (String value) {
                            if (value == 'rename') {
                              rename(project);
                            } else if (value == 'edit') {
                              _editProject(project);
                            } else if (value == 'duplicate') {
                              _duplicateProject(project);
                            } else if (value == 'delete') {
                              _deleteProject(project);
                            }
                          },
                          itemBuilder: (_) => const <PopupMenuEntry<String>>[
                            PopupMenuItem(
                                value: 'rename', child: Text('Rename')),
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                                value: 'duplicate', child: Text('Duplicate')),
                            PopupMenuItem(
                                value: 'delete', child: Text('Delete')),
                          ],
                        ),
                        onTap: () => _openProject(project),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNew,
        icon: const Icon(Icons.add),
        label: const Text('New Project'),
      ),
    );
  }
}
