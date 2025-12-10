# Cable Mapping Application

Aplikasi Flutter untuk mapping kabel menggunakan CustomPainter dengan fitur interaktif seperti CorelDraw/CAD.

## Fitur Utama

### 1. **Gambar Kabel Multi-Core**
- Menggambar kabel dengan multiple core (warna berbeda)
- Setiap core dapat memiliki warna dan label sendiri
- Kabel dapat memiliki label

### 2. **Elemen Jaringan**
- **Node**: Titik koneksi (connection, split, endpoint)
- **Closure**: Box untuk closure
- **ODP** (Optical Distribution Point): Hexagon shape
- **ODC** (Optical Distribution Cabinet): Rounded rectangle
- **Splitter**: Circle dengan ratio split (1:2, 1:4, dll)

### 3. **Interaksi**
- **Klik kabel**: Select kabel untuk melihat detail
- **Klik node**: Select node
- **Long press kabel**: Split kabel pada titik tersebut
- **Drag node**: Pindahkan node dengan drag
- **Drag untuk gambar kabel**: Tarik untuk membuat kabel baru
- **Zoom/Pan**: 
  - Pinch to zoom
  - Drag untuk pan
  - Tombol zoom in/out di toolbar
  - Reset zoom

### 4. **Toolbar**
- **Select**: Mode select (default)
- **Cable**: Mode untuk menggambar kabel baru (drag untuk draw)
- **Node**: Tambah node baru (click untuk place)
- **Closure**: Tambah closure (click untuk place)
- **ODP**: Tambah ODP (click untuk place)
- **ODC**: Tambah ODC (click untuk place)
- **Splitter**: Tambah splitter (click untuk place)
- **Zoom controls**: Zoom in, zoom out, reset zoom
- **Delete**: Hapus item yang terpilih
- **Clear**: Hapus semua item

## Struktur Project

```
lib/
├── main.dart                    # Entry point dan UI utama
├── models/
│   ├── cable_model.dart         # Model data (Cable, Node, Closure, ODP, ODC, Splitter)
│   └── cable_map_state.dart    # State management untuk cable map
├── painters/
│   └── cable_painter.dart      # CustomPainter untuk menggambar semua elemen
└── widgets/
    ├── cable_map_canvas.dart   # Widget canvas dengan zoom/pan
    └── toolbar.dart            # Toolbar dengan tools
```

## Cara Menggunakan

### Menjalankan Aplikasi

```bash
flutter run
```

### Menggambar Kabel
1. Pilih tool "Cable" di toolbar
2. Klik dan drag di canvas untuk menggambar kabel
3. Lepas untuk menyelesaikan kabel

### Menambah Node/Equipment
1. Pilih tool yang diinginkan (Node, Closure, ODP, ODC, atau Splitter)
2. Klik di canvas untuk menempatkan item

### Split Kabel
1. Long press pada kabel yang ingin di-split
2. Kabel akan terbagi menjadi dua dengan split node di tengah

### Zoom dan Pan
- **Pinch gesture**: Zoom in/out
- **Drag dengan 1 jari**: Pan canvas
- **Toolbar buttons**: Zoom in, zoom out, reset zoom

### Select dan Delete
1. Klik item untuk select
2. Klik tombol delete untuk menghapus item yang terpilih

## Teknologi

- **Flutter**: Framework UI
- **CustomPainter**: Untuk menggambar custom graphics
- **GestureDetector**: Untuk handling interaksi (tap, drag, pinch)

## Model Data

### Cable
- `id`: Unique identifier
- `points`: List titik untuk path kabel
- `cores`: List core dengan warna berbeda
- `thickness`: Ketebalan kabel
- `label`: Label kabel

### Node
- `id`: Unique identifier
- `position`: Posisi node
- `type`: Tipe node (connection, split, endpoint)
- `size`: Ukuran node
- `color`: Warna node
- `label`: Label node

### Closure, ODP, ODC, Splitter
- Masing-masing memiliki `id`, `position`, `label`, dan `color`

## Fitur Lanjutan yang Bisa Ditambahkan

- [ ] Save/Load project ke file
- [ ] Undo/Redo
- [ ] Copy/Paste items
- [ ] Grid dan snap to grid
- [ ] Measurement tools
- [ ] Export ke gambar (PNG, SVG)
- [ ] Layer management
- [ ] Property panel untuk edit item
- [ ] Connection management antara kabel dan node
- [ ] Search dan filter items

## Lisensi

MIT License
