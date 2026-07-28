class BoardConfig {
  final String label;
  final String board; 
  final String assetPath; 

  const BoardConfig({
    required this.label,
    required this.board,
    required this.assetPath,
  });
}


const List<BoardConfig> boardConfigs = [
  BoardConfig(
    label: 'Cultural',
    board: 'cultural',
    assetPath: 'assets/images/cult.jpeg',
  ),
  BoardConfig(
    label: 'Tech',
    board: 'tech',
    assetPath: 'assets/images/tech.jpeg',
  ),
  BoardConfig(
    label: 'Sports',
    board: 'sports',
    assetPath: 'assets/images/sports.jpeg',
  ),
  BoardConfig(
    label: 'Academics',
    board: 'academic',
    assetPath: 'assets/images/academics.jpeg',
  ),
  BoardConfig(
    label: 'Hostels',
    board: 'hostels',
    assetPath: 'assets/images/hostel.jpg',
  ),
  BoardConfig(
    label: 'Workshops',
    board: 'workshops',
    assetPath: 'assets/images/ws.jpeg',
  ),
];

BoardConfig boardConfigFor(String board) {
  return boardConfigs.firstWhere(
    (c) => c.board.toLowerCase() == board.toLowerCase(),
    orElse: () => BoardConfig(
      label: board.isEmpty
          ? 'Board'
          : '${board[0].toUpperCase()}${board.substring(1)}',
      board: board,
      assetPath: '',
    ),
  );
}
