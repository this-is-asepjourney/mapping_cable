import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/cable_model.dart';
import 'models/cable_map_state.dart';
import 'widgets/cable_map_canvas.dart';
import 'widgets/toolbar.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cable Mapping',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const CableMappingScreen(),
    );
  }
}

class CableMappingScreen extends StatefulWidget {
  const CableMappingScreen({super.key});

  @override
  State<CableMappingScreen> createState() => _CableMappingScreenState();
}

class _CableMappingScreenState extends State<CableMappingScreen> {
  CableMapState _state = CableMapState();
  ToolMode _selectedMode = ToolMode.select;
  String? _selectedCableId;
  String? _selectedNodeId;
  final GlobalKey<CableMapCanvasState> _canvasKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _initializeSampleData();
  }

  void _initializeSampleData() {
    // Sample data untuk demo
    setState(() {
      _state = _state
          .addNode(Node(
            id: 'node1',
            position: const Offset(100, 100),
            type: NodeType.endpoint,
            label: 'Node 1',
          ))
          .addNode(Node(
            id: 'node2',
            position: const Offset(300, 200),
            type: NodeType.connection,
            label: 'Node 2',
          ))
          .addCable(Cable(
            id: 'cable1',
            points: const [
              Offset(100, 100),
              Offset(200, 150),
              Offset(300, 200),
            ],
            cores: [
              CableCore(id: 'core1', color: Colors.blue),
              CableCore(id: 'core2', color: Colors.red),
              CableCore(id: 'core3', color: Colors.green),
            ],
            label: 'Cable 1',
          ))
          .addClosure(Closure(
            id: 'closure1',
            position: const Offset(400, 300),
            label: 'Closure 1',
          ))
          .addODP(ODP(
            id: 'odp1',
            position: const Offset(500, 150),
            label: 'ODP-001',
          ))
          .addODC(ODC(
            id: 'odc1',
            position: const Offset(600, 400),
            label: 'ODC-001',
          ))
          .addSplitter(Splitter(
            id: 'splitter1',
            position: const Offset(200, 300),
            splitRatio: 4,
            label: 'Splitter 1:4',
          ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cable Mapping Application'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Toolbar(
            selectedMode: _selectedMode,
            onModeChanged: (mode) {
              setState(() {
                _selectedMode = mode;
              });
            },
            onZoomIn: () {
              _canvasKey.currentState?.zoomIn();
            },
            onZoomOut: () {
              _canvasKey.currentState?.zoomOut();
            },
            onResetZoom: () {
              _canvasKey.currentState?.resetZoom();
            },
            onDelete: _handleDelete,
            onClear: _handleClear,
          ),
          Expanded(
            child: GestureDetector(
              onTapDown: _selectedMode != ToolMode.select
                  ? (details) {
                      _handleAddItem(details.localPosition);
                    }
                  : null,
              child: CableMapCanvas(
                key: _canvasKey,
                state: _state,
                onStateChanged: (newState) {
                  setState(() {
                    _state = newState;
                  });
                },
                onCableSelected: (cableId) {
                  setState(() {
                    _selectedCableId = cableId;
                    _selectedNodeId = null;
                  });
                },
                onNodeSelected: (nodeId) {
                  setState(() {
                    _selectedNodeId = nodeId;
                    _selectedCableId = null;
                  });
                },
              ),
            ),
          ),
          // Info panel
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(
                top: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Mode: ${_getModeName(_selectedMode)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 16),
                if (_selectedCableId != null)
                  Text('Selected Cable: $_selectedCableId'),
                if (_selectedNodeId != null)
                  Text('Selected Node: $_selectedNodeId'),
                const Spacer(),
                Text(
                  'Total: ${_state.cables.length} cables, '
                  '${_state.nodes.length} nodes, '
                  '${_state.closures.length} closures',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getModeName(ToolMode mode) {
    switch (mode) {
      case ToolMode.select:
        return 'Select';
      case ToolMode.addCable:
        return 'Add Cable (Drag to draw)';
      case ToolMode.addNode:
        return 'Add Node (Click to place)';
      case ToolMode.addClosure:
        return 'Add Closure (Click to place)';
      case ToolMode.addODP:
        return 'Add ODP (Click to place)';
      case ToolMode.addODC:
        return 'Add ODC (Click to place)';
      case ToolMode.addSplitter:
        return 'Add Splitter (Click to place)';
    }
  }

  void _handleAddItem(Offset position) {
    // Note: Position perlu dikonversi dari screen ke world coordinates
    // Untuk simplicity, kita asumsikan scale = 1 dan pan = 0
    // Dalam implementasi lengkap, perlu akses ke transform canvas
    setState(() {
      switch (_selectedMode) {
        case ToolMode.addNode:
          _state = _state.addNode(Node(
            id: 'node_${DateTime.now().millisecondsSinceEpoch}',
            position: position,
            type: NodeType.connection,
            label: 'Node ${_state.nodes.length + 1}',
          ));
          break;
        case ToolMode.addClosure:
          _state = _state.addClosure(Closure(
            id: 'closure_${DateTime.now().millisecondsSinceEpoch}',
            position: position,
            label: 'Closure ${_state.closures.length + 1}',
          ));
          break;
        case ToolMode.addODP:
          _state = _state.addODP(ODP(
            id: 'odp_${DateTime.now().millisecondsSinceEpoch}',
            position: position,
            label: 'ODP-${_state.odps.length + 1}',
          ));
          break;
        case ToolMode.addODC:
          _state = _state.addODC(ODC(
            id: 'odc_${DateTime.now().millisecondsSinceEpoch}',
            position: position,
            label: 'ODC-${_state.odcs.length + 1}',
          ));
          break;
        case ToolMode.addSplitter:
          _state = _state.addSplitter(Splitter(
            id: 'splitter_${DateTime.now().millisecondsSinceEpoch}',
            position: position,
            splitRatio: 2,
            label: 'Splitter 1:2',
          ));
          break;
        default:
          break;
      }
    });
  }

  void _handleDelete() {
    if (_selectedCableId != null) {
      setState(() {
        _state = _state.removeItem(_selectedCableId!);
        _selectedCableId = null;
      });
    } else if (_selectedNodeId != null) {
      setState(() {
        _state = _state.removeItem(_selectedNodeId!);
        _selectedNodeId = null;
      });
    }
  }

  void _handleClear() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All'),
        content: const Text('Are you sure you want to clear all items?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _state = CableMapState();
                _selectedCableId = null;
                _selectedNodeId = null;
              });
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
