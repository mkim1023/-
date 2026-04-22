import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

class AppProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  bool _isDarkMode = true;
  bool _isLoggedIn = false;
  UserModel? _currentUser;
  String? _currentTeamId;

  // 데이터 저장소
  List<TeamModel> _teams = [];
  List<UserModel> _users = [];
  List<MatchModel> _matches = [];
  List<StadiumModel> _stadiums = [];
  List<JoinRequestModel> _joinRequests = [];
  List<MvpVote> _mvpVotes = [];
  List<MvpRecord> _mvpRecords = [];
  List<PlayerMatchRecord> _playerRecords = [];

  bool get isDarkMode => _isDarkMode;
  bool get isLoggedIn => _isLoggedIn;
  UserModel? get currentUser => _currentUser;
  String? get currentTeamId => _currentTeamId;
  List<TeamModel> get teams => _teams;
  List<UserModel> get users => _users;
  List<MatchModel> get matches => _matches;
  List<StadiumModel> get stadiums => _stadiums;
  List<JoinRequestModel> get joinRequests => _joinRequests;
  List<MvpRecord> get mvpRecords => _mvpRecords;
  List<PlayerMatchRecord> get playerRecords => _playerRecords;

  AppProvider() {
    _loadTheme();
    _initSampleData();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    notifyListeners();
  }

  void _initSampleData() {
    final now = DateTime.now();

    // 샘플 유저
    _users = [
      UserModel(id: 'user1', name: '김민준', phone: '010-1234-5678', createdAt: now, isMercenary: true, preferredPosition: Position.fwd, mercenaryRating: 4.5, mercenaryGames: 12),
      UserModel(id: 'user2', name: '이서준', phone: '010-2345-6789', createdAt: now, isMercenary: true, preferredPosition: Position.mid, mercenaryRating: 4.2, mercenaryGames: 8),
      UserModel(id: 'user3', name: '박도윤', phone: '010-3456-7890', createdAt: now, isMercenary: true, preferredPosition: Position.def, mercenaryRating: 3.8, mercenaryGames: 5),
      UserModel(id: 'user4', name: '최시우', phone: '010-4567-8901', createdAt: now, isReferee: true, hasRefereeLicense: true, refereeRating: 4.7, refereeGames: 25),
      UserModel(id: 'user5', name: '정준서', phone: '010-5678-9012', createdAt: now, isReferee: true, hasRefereeLicense: false, refereeRating: 4.1, refereeGames: 10),
      UserModel(id: 'user6', name: '강하은', phone: '010-6789-0123', createdAt: now, isMercenary: true, preferredPosition: Position.gk, mercenaryRating: 4.8, mercenaryGames: 20),
    ];

    // 샘플 팀
    _teams = [
      TeamModel(id: 'team1', name: 'FC 서울스타', region: '서울', description: '서울 최강 팀!', leaderId: 'user1', memberIds: ['user1', 'user2'], wins: 15, draws: 3, losses: 2, rating: 4.5, tier: TierType.gold, rankStars: 7, createdAt: now),
      TeamModel(id: 'team2', name: '부산 드래곤즈', region: '부산', description: '부산의 자존심!', leaderId: 'user3', memberIds: ['user3'], wins: 10, draws: 5, losses: 5, rating: 4.1, tier: TierType.silver, rankStars: 4, createdAt: now),
      TeamModel(id: 'team3', name: '대구 FC', region: '대구', description: '대구의 강자', leaderId: 'user4', memberIds: ['user4'], wins: 20, draws: 2, losses: 1, rating: 4.8, tier: TierType.diamond, rankStars: 9, createdAt: now),
      TeamModel(id: 'team4', name: '인천 유나이티드', region: '인천', description: '인천 대표팀', leaderId: 'user5', memberIds: ['user5'], wins: 7, draws: 2, losses: 8, rating: 3.5, tier: TierType.bronze, rankStars: 2, createdAt: now),
      TeamModel(id: 'team5', name: '광주 FC', region: '광주', description: '광주 최고!', leaderId: 'user6', memberIds: ['user6'], wins: 12, draws: 4, losses: 4, rating: 4.3, tier: TierType.platinum, rankStars: 8, createdAt: now),
    ];

    // 샘플 경기장
    _stadiums = [
      StadiumModel(id: 'stadium1', name: '올림픽 축구장', address: '서울시 송파구 올림픽로 424', region: '서울', registeredById: 'user1', capacity: 22, hasChangingRoom: true, hasParking: true, hasShower: true, hourlyFee: 80000, rating: 4.5, reviewCount: 23, createdAt: now),
      StadiumModel(id: 'stadium2', name: '강남 풋살파크', address: '서울시 강남구 테헤란로 152', region: '서울', registeredById: 'user2', capacity: 14, hasChangingRoom: true, hasParking: false, hasShower: false, hourlyFee: 50000, rating: 4.2, reviewCount: 15, createdAt: now),
      StadiumModel(id: 'stadium3', name: '부산 드림파크', address: '부산시 해운대구 해운대로 100', region: '부산', registeredById: 'user3', capacity: 22, hasChangingRoom: true, hasParking: true, hasShower: true, hourlyFee: 70000, rating: 4.7, reviewCount: 31, createdAt: now),
    ];

    // 샘플 경기
    _matches = [
      MatchModel(id: 'match1', hostTeamId: 'team1', guestTeamId: 'team2', stadiumId: 'stadium1', type: MatchType.ranked, status: MatchStatus.confirmed, matchDate: now.add(const Duration(days: 3)), refereeId: 'user4', createdAt: now),
      MatchModel(id: 'match2', hostTeamId: 'team3', guestTeamId: null, stadiumId: 'stadium3', type: MatchType.normal, status: MatchStatus.pending, matchDate: now.add(const Duration(days: 5)), createdAt: now, description: '같이 축구할 팀 구합니다!'),
      MatchModel(id: 'match3', hostTeamId: 'team1', guestTeamId: 'team2', stadiumId: 'stadium1', type: MatchType.normal, status: MatchStatus.completed, matchDate: now.subtract(const Duration(days: 2)), hostScore: 3, guestScore: 2, hostConfirmed: true, guestConfirmed: true, createdAt: now),
      MatchModel(id: 'match4', hostTeamId: 'team4', guestTeamId: 'team5', stadiumId: 'stadium2', type: MatchType.normal, status: MatchStatus.completed, matchDate: now.subtract(const Duration(days: 5)), hostScore: 2, guestScore: 3, hostConfirmed: true, guestConfirmed: true, createdAt: now),
    ];

    // 샘플 가입 신청
    _joinRequests = [
      JoinRequestModel(id: 'req1', userId: 'user2', teamId: 'team1', status: JoinStatus.pending, message: '열심히 하겠습니다!', createdAt: now),
    ];

    // 자동 로그인 (데모용)
    _currentUser = _users[0];
    _currentTeamId = 'team1';
    _isLoggedIn = true;

    // 샘플 MVP 데이터
    _addSampleMvpData();
  }

  // === 팀 기능 ===
  void createTeam(String name, String region, String description) {
    final team = TeamModel(
      id: _uuid.v4(),
      name: name,
      region: region,
      description: description,
      leaderId: _currentUser!.id,
      memberIds: [_currentUser!.id],
      createdAt: DateTime.now(),
    );
    _teams.add(team);
    _currentTeamId = team.id;
    _currentUser = _currentUser!.copyWith(teamId: team.id);
    notifyListeners();
  }

  void requestJoinTeam(String teamId, String message) {
    final req = JoinRequestModel(
      id: _uuid.v4(),
      userId: _currentUser!.id,
      teamId: teamId,
      message: message,
      createdAt: DateTime.now(),
    );
    _joinRequests.add(req);
    notifyListeners();
  }

  void respondJoinRequest(String requestId, bool approved) {
    final idx = _joinRequests.indexWhere((r) => r.id == requestId);
    if (idx != -1) {
      final req = _joinRequests[idx];
      _joinRequests[idx] = req.copyWith(status: approved ? JoinStatus.approved : JoinStatus.rejected);
      if (approved) {
        final teamIdx = _teams.indexWhere((t) => t.id == req.teamId);
        if (teamIdx != -1) {
          final updatedMembers = [..._teams[teamIdx].memberIds, req.userId];
          _teams[teamIdx] = _teams[teamIdx].copyWith(memberIds: updatedMembers);
        }
      }
      notifyListeners();
    }
  }

  List<JoinRequestModel> getTeamJoinRequests(String teamId) {
    return _joinRequests.where((r) => r.teamId == teamId && r.status == JoinStatus.pending).toList();
  }

  TeamModel? getTeamById(String id) => _teams.firstWhere((t) => t.id == id, orElse: () => _teams.first);
  UserModel? getUserById(String id) => _users.firstWhere((u) => u.id == id, orElse: () => _users.first);
  StadiumModel? getStadiumById(String id) => _stadiums.firstWhere((s) => s.id == id, orElse: () => _stadiums.first);

  // === 경기 기능 ===
  void createMatch({
    required MatchType type,
    required DateTime matchDate,
    String? stadiumId,
    String? description,
  }) {
    final match = MatchModel(
      id: _uuid.v4(),
      hostTeamId: _currentTeamId!,
      stadiumId: stadiumId,
      type: type,
      matchDate: matchDate,
      description: description,
      createdAt: DateTime.now(),
    );
    _matches.add(match);
    notifyListeners();
  }

  void applyForMatch(String matchId) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx != -1) {
      _matches[idx] = _matches[idx].copyWith(
        guestTeamId: _currentTeamId,
        status: MatchStatus.confirmed,
      );
      notifyListeners();
    }
  }

  void submitMatchResult(String matchId, int hostScore, int guestScore) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx != -1) {
      final isHost = _matches[idx].hostTeamId == _currentTeamId;
      _matches[idx] = _matches[idx].copyWith(
        hostScore: hostScore,
        guestScore: guestScore,
        hostConfirmed: isHost ? true : _matches[idx].hostConfirmed,
        guestConfirmed: !isHost ? true : _matches[idx].guestConfirmed,
        status: MatchStatus.waitingResult,
      );
      _checkMatchResultConfirmation(matchId);
      notifyListeners();
    }
  }

  void confirmMatchResult(String matchId) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx != -1) {
      final isHost = _matches[idx].hostTeamId == _currentTeamId;
      _matches[idx] = _matches[idx].copyWith(
        hostConfirmed: isHost ? true : _matches[idx].hostConfirmed,
        guestConfirmed: !isHost ? true : _matches[idx].guestConfirmed,
      );
      _checkMatchResultConfirmation(matchId);
      notifyListeners();
    }
  }

  void _checkMatchResultConfirmation(String matchId) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx != -1 && _matches[idx].hostConfirmed && _matches[idx].guestConfirmed) {
      _matches[idx] = _matches[idx].copyWith(status: MatchStatus.completed);
      _updateTeamStats(matchId);
    }
  }

  void _updateTeamStats(String matchId) {
    final match = _matches.firstWhere((m) => m.id == matchId);
    if (match.hostScore == null || match.guestScore == null) return;

    final hostIdx = _teams.indexWhere((t) => t.id == match.hostTeamId);
    final guestIdx = _teams.indexWhere((t) => t.id == match.guestTeamId);

    if (match.type == MatchType.ranked) {
      // 랭크전: 별 부여
      if (hostIdx != -1 && match.hostScore! > match.guestScore!) {
        final stars = _teams[hostIdx].rankStars + 1;
        _teams[hostIdx] = _teams[hostIdx].copyWith(
          wins: _teams[hostIdx].wins + 1,
          rankStars: stars >= 10 ? 0 : stars,
          tier: stars >= 10 ? _getNextTier(_teams[hostIdx].tier) : _teams[hostIdx].tier,
        );
      } else if (guestIdx != -1 && match.guestScore! > match.hostScore!) {
        final stars = _teams[guestIdx].rankStars + 1;
        _teams[guestIdx] = _teams[guestIdx].copyWith(
          wins: _teams[guestIdx].wins + 1,
          rankStars: stars >= 10 ? 0 : stars,
          tier: stars >= 10 ? _getNextTier(_teams[guestIdx].tier) : _teams[guestIdx].tier,
        );
      }
    } else {
      // 일반전
      if (hostIdx != -1) {
        if (match.hostScore! > match.guestScore!) {
          _teams[hostIdx] = _teams[hostIdx].copyWith(wins: _teams[hostIdx].wins + 1);
        } else if (match.hostScore! < match.guestScore!) {
          _teams[hostIdx] = _teams[hostIdx].copyWith(losses: _teams[hostIdx].losses + 1);
        } else {
          _teams[hostIdx] = _teams[hostIdx].copyWith(draws: _teams[hostIdx].draws + 1);
        }
      }
      if (guestIdx != -1) {
        if (match.guestScore! > match.hostScore!) {
          _teams[guestIdx] = _teams[guestIdx].copyWith(wins: _teams[guestIdx].wins + 1);
        } else if (match.guestScore! < match.hostScore!) {
          _teams[guestIdx] = _teams[guestIdx].copyWith(losses: _teams[guestIdx].losses + 1);
        } else {
          _teams[guestIdx] = _teams[guestIdx].copyWith(draws: _teams[guestIdx].draws + 1);
        }
      }
    }
    notifyListeners();
  }

  TierType _getNextTier(TierType current) {
    switch (current) {
      case TierType.bronze: return TierType.silver;
      case TierType.silver: return TierType.gold;
      case TierType.gold: return TierType.platinum;
      case TierType.platinum: return TierType.diamond;
      case TierType.diamond: return TierType.diamond;
    }
  }

  void rateReferee(String matchId, double rating) {
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx != -1) {
      final isHost = _matches[idx].hostTeamId == _currentTeamId;
      _matches[idx] = _matches[idx].copyWith(
        refereeRatingByHost: isHost ? rating : _matches[idx].refereeRatingByHost,
        refereeRatingByGuest: !isHost ? rating : _matches[idx].refereeRatingByGuest,
      );
      notifyListeners();
    }
  }

  // === 경기장 기능 ===
  void registerStadium({
    required String name,
    required String address,
    required String region,
    required int capacity,
    required bool hasChangingRoom,
    required bool hasParking,
    required bool hasShower,
    required int hourlyFee,
  }) {
    final stadium = StadiumModel(
      id: _uuid.v4(),
      name: name,
      address: address,
      region: region,
      registeredById: _currentUser!.id,
      capacity: capacity,
      hasChangingRoom: hasChangingRoom,
      hasParking: hasParking,
      hasShower: hasShower,
      hourlyFee: hourlyFee,
      createdAt: DateTime.now(),
    );
    _stadiums.add(stadium);
    notifyListeners();
  }

  // === 용병/심판 기능 ===
  void registerAsMercenary(Position position) {
    _currentUser = _currentUser!.copyWith(isMercenary: true, preferredPosition: position);
    final idx = _users.indexWhere((u) => u.id == _currentUser!.id);
    if (idx != -1) _users[idx] = _currentUser!;
    notifyListeners();
  }

  void registerAsReferee(bool hasLicense) {
    _currentUser = _currentUser!.copyWith(isReferee: true, hasRefereeLicense: hasLicense);
    final idx = _users.indexWhere((u) => u.id == _currentUser!.id);
    if (idx != -1) _users[idx] = _currentUser!;
    notifyListeners();
  }

  void rateMercenary(String userId, double rating) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      final user = _users[idx];
      final totalRating = user.mercenaryRating * user.mercenaryGames + rating;
      final newGames = user.mercenaryGames + 1;
      _users[idx] = user.copyWith(
        mercenaryRating: totalRating / newGames,
        mercenaryGames: newGames,
      );
      notifyListeners();
    }
  }

  List<UserModel> getMercenariesByPosition(Position? position) {
    if (position == null) return _users.where((u) => u.isMercenary).toList();
    return _users.where((u) => u.isMercenary && u.preferredPosition == position).toList();
  }

  List<UserModel> getReferees() => _users.where((u) => u.isReferee).toList();

  // 랭킹 (승률 기준)
  List<TeamModel> get rankedTeams {
    final sorted = [..._teams];
    sorted.sort((a, b) {
      if (b.tier.index != a.tier.index) return b.tier.index.compareTo(a.tier.index);
      if (b.rankStars != a.rankStars) return b.rankStars.compareTo(a.rankStars);
      return b.winRate.compareTo(a.winRate);
    });
    return sorted;
  }

  List<MatchModel> getOpenMatches() {
    return _matches.where((m) => m.status == MatchStatus.pending && m.guestTeamId == null).toList();
  }

  List<MatchModel> getMyTeamMatches() {
    if (_currentTeamId == null) return [];
    return _matches.where((m) => m.hostTeamId == _currentTeamId || m.guestTeamId == _currentTeamId).toList();
  }

  // === MVP 시스템 ===

  // 경기 참가 선수 등록
  void registerPlayerRecord(String matchId, String playerId, String playerName, String teamId, {int goals = 0, int assists = 0}) {
    final existing = _playerRecords.where((r) => r.matchId == matchId && r.playerId == playerId).isNotEmpty;
    if (!existing) {
      _playerRecords.add(PlayerMatchRecord(
        id: _uuid.v4(),
        matchId: matchId,
        playerId: playerId,
        playerName: playerName,
        teamId: teamId,
        goals: goals,
        assists: assists,
        createdAt: DateTime.now(),
      ));
      notifyListeners();
    }
  }

  // MVP 투표 (상대팀 선수에게만 투표 가능)
  bool voteMvp(String matchId, String candidateId) {
    // 이미 투표했는지 확인
    final alreadyVoted = _mvpVotes.any((v) => v.matchId == matchId && v.voterId == _currentUser!.id);
    if (alreadyVoted) return false;

    // 자기 팀 선수인지 확인
    final candidateRecord = _playerRecords.firstWhere(
      (r) => r.matchId == matchId && r.playerId == candidateId,
      orElse: () => PlayerMatchRecord(id: '', matchId: '', playerId: '', playerName: '', teamId: '', createdAt: DateTime.now()),
    );
    if (candidateRecord.teamId == _currentTeamId) return false;

    _mvpVotes.add(MvpVote(
      id: _uuid.v4(),
      matchId: matchId,
      voterId: _currentUser!.id,
      candidateId: candidateId,
      createdAt: DateTime.now(),
    ));
    notifyListeners();
    return true;
  }

  // MVP 확정 (투표 마감 후)
  void finalizeMvp(String matchId) {
    final matchVotes = _mvpVotes.where((v) => v.matchId == matchId).toList();
    if (matchVotes.isEmpty) return;

    // 가장 많은 표 받은 선수
    final voteCount = <String, int>{};
    for (final vote in matchVotes) {
      voteCount[vote.candidateId] = (voteCount[vote.candidateId] ?? 0) + 1;
    }

    final mvpId = voteCount.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    final mvpRecord = _playerRecords.firstWhere(
      (r) => r.matchId == matchId && r.playerId == mvpId,
      orElse: () => PlayerMatchRecord(id: '', matchId: '', playerId: '', playerName: '', teamId: '', createdAt: DateTime.now()),
    );

    if (mvpRecord.id.isEmpty) return;

    final match = _matches.firstWhere((m) => m.id == matchId);
    final team = _teams.firstWhere((t) => t.id == mvpRecord.teamId, orElse: () => _teams.first);

    _mvpRecords.add(MvpRecord(
      id: _uuid.v4(),
      matchId: matchId,
      playerId: mvpId,
      playerName: mvpRecord.playerName,
      teamId: mvpRecord.teamId,
      teamName: team.name,
      voteCount: voteCount[mvpId] ?? 0,
      matchDate: match.matchDate,
    ));
    notifyListeners();
  }

  // 경기별 MVP 가져오기
  MvpRecord? getMvpByMatch(String matchId) {
    try {
      return _mvpRecords.firstWhere((r) => r.matchId == matchId);
    } catch (_) {
      return null;
    }
  }

  // 선수별 MVP 횟수
  int getMvpCount(String playerId) {
    return _mvpRecords.where((r) => r.playerId == playerId).length;
  }

  // 경기 참가 선수 목록
  List<PlayerMatchRecord> getMatchPlayers(String matchId) {
    return _playerRecords.where((r) => r.matchId == matchId).toList();
  }

  // MVP 투표 여부 확인
  bool hasVotedMvp(String matchId) {
    return _mvpVotes.any((v) => v.matchId == matchId && v.voterId == _currentUser?.id);
  }

  // 경기별 투표 현황
  Map<String, int> getMvpVoteCount(String matchId) {
    final matchVotes = _mvpVotes.where((v) => v.matchId == matchId).toList();
    final voteCount = <String, int>{};
    for (final vote in matchVotes) {
      voteCount[vote.candidateId] = (voteCount[vote.candidateId] ?? 0) + 1;
    }
    return voteCount;
  }

  // 시즌 MVP 랭킹 (MVP 횟수 기준)
  List<Map<String, dynamic>> getMvpRanking() {
    final ranking = <String, Map<String, dynamic>>{};
    for (final record in _mvpRecords) {
      if (!ranking.containsKey(record.playerId)) {
        ranking[record.playerId] = {
          'playerId': record.playerId,
          'playerName': record.playerName,
          'teamName': record.teamName,
          'count': 0,
        };
      }
      ranking[record.playerId]!['count'] = (ranking[record.playerId]!['count'] as int) + 1;
    }
    final list = ranking.values.toList();
    list.sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));
    return list;
  }

  // 샘플 MVP 데이터 추가
  void _addSampleMvpData() {
    final now = DateTime.now();
    // 완료된 경기에 샘플 선수 기록 추가
    _playerRecords = [
      // match3: team1(FC 서울스타) vs team2(부산 드래곤즈) - team1 승리 3:2
      PlayerMatchRecord(id: _uuid.v4(), matchId: 'match3', playerId: 'user1', playerName: '김민준', teamId: 'team1', goals: 2, assists: 1, isMvp: true, createdAt: now),
      PlayerMatchRecord(id: _uuid.v4(), matchId: 'match3', playerId: 'user2', playerName: '이서준', teamId: 'team1', goals: 1, assists: 0, createdAt: now),
      PlayerMatchRecord(id: _uuid.v4(), matchId: 'match3', playerId: 'user3', playerName: '박도윤', teamId: 'team2', goals: 1, assists: 1, createdAt: now),
      PlayerMatchRecord(id: _uuid.v4(), matchId: 'match3', playerId: 'user6', playerName: '강하은', teamId: 'team2', goals: 1, assists: 0, createdAt: now),
      // match4: team4 vs team5
      PlayerMatchRecord(id: _uuid.v4(), matchId: 'match4', playerId: 'user4', playerName: '최시우', teamId: 'team4', goals: 0, assists: 1, createdAt: now),
      PlayerMatchRecord(id: _uuid.v4(), matchId: 'match4', playerId: 'user5', playerName: '정준서', teamId: 'team5', goals: 2, assists: 0, createdAt: now),
    ];

    _mvpRecords = [
      MvpRecord(
        id: _uuid.v4(),
        matchId: 'match3',
        playerId: 'user3',
        playerName: '박도윤',
        teamId: 'team2',
        teamName: '부산 드래곤즈',
        voteCount: 6,
        matchDate: now.subtract(const Duration(days: 2)),
      ),
    ];
  }
}
