import 'package:flutter/material.dart';

// 티어 시스템
enum TierType { bronze, silver, gold, platinum, diamond }

extension TierTypeExt on TierType {
  String get name {
    switch (this) {
      case TierType.bronze: return '브론즈';
      case TierType.silver: return '실버';
      case TierType.gold: return '골드';
      case TierType.platinum: return '플래티넘';
      case TierType.diamond: return '다이아';
    }
  }

  Color get color {
    switch (this) {
      case TierType.bronze: return const Color(0xFFCD7F32);
      case TierType.silver: return const Color(0xFFC0C0C0);
      case TierType.gold: return const Color(0xFFFFD700);
      case TierType.platinum: return const Color(0xFF00FFCC);
      case TierType.diamond: return const Color(0xFF00BFFF);
    }
  }

  String get icon {
    switch (this) {
      case TierType.bronze: return '🥉';
      case TierType.silver: return '🥈';
      case TierType.gold: return '🥇';
      case TierType.platinum: return '💎';
      case TierType.diamond: return '👑';
    }
  }
}

// 포지션
enum Position { gk, def, mid, fwd }

extension PositionExt on Position {
  String get name {
    switch (this) {
      case Position.gk: return 'GK';
      case Position.def: return 'DF';
      case Position.mid: return 'MF';
      case Position.fwd: return 'FW';
    }
  }

  Color get color {
    switch (this) {
      case Position.gk: return const Color(0xFFFF6B35);
      case Position.def: return const Color(0xFF3399FF);
      case Position.mid: return const Color(0xFF9B59B6);
      case Position.fwd: return const Color(0xFFFF4444);
    }
  }

  String get fullName {
    switch (this) {
      case Position.gk: return '골키퍼';
      case Position.def: return '수비수';
      case Position.mid: return '미드필더';
      case Position.fwd: return '공격수';
    }
  }
}

// 경기 타입
enum MatchType { normal, ranked }

// 경기 상태
enum MatchStatus { pending, confirmed, inProgress, waitingResult, completed, cancelled }

// 가입 신청 상태
enum JoinStatus { pending, approved, rejected }

// MVP 투표 모델
class MvpVote {
  final String id;
  final String matchId;
  final String voterId;     // 투표한 사람
  final String candidateId; // 투표 받은 사람
  final DateTime createdAt;

  MvpVote({
    required this.id,
    required this.matchId,
    required this.voterId,
    required this.candidateId,
    required this.createdAt,
  });
}

// MVP 기록 모델
class MvpRecord {
  final String id;
  final String matchId;
  final String playerId;
  final String playerName;
  final String teamId;
  final String teamName;
  final int voteCount;
  final DateTime matchDate;

  MvpRecord({
    required this.id,
    required this.matchId,
    required this.playerId,
    required this.playerName,
    required this.teamId,
    required this.teamName,
    required this.voteCount,
    required this.matchDate,
  });
}

// 선수 기록 모델 (골, 어시스트)
class PlayerMatchRecord {
  final String id;
  final String matchId;
  final String playerId;
  final String playerName;
  final String teamId;
  final int goals;
  final int assists;
  final bool isMvp;
  final DateTime createdAt;

  PlayerMatchRecord({
    required this.id,
    required this.matchId,
    required this.playerId,
    required this.playerName,
    required this.teamId,
    this.goals = 0,
    this.assists = 0,
    this.isMvp = false,
    required this.createdAt,
  });
}

// 팀 모델
class TeamModel {
  final String id;
  final String name;
  final String region;
  final String description;
  final String leaderId;
  final List<String> memberIds;
  final int wins;
  final int draws;
  final int losses;
  final double rating;
  final TierType tier;
  final int rankStars;
  final int rankPoints;
  final DateTime createdAt;
  final String? logoUrl;

  TeamModel({
    required this.id,
    required this.name,
    required this.region,
    required this.description,
    required this.leaderId,
    this.memberIds = const [],
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
    this.rating = 0.0,
    this.tier = TierType.bronze,
    this.rankStars = 0,
    this.rankPoints = 0,
    required this.createdAt,
    this.logoUrl,
  });

  int get totalGames => wins + draws + losses;
  double get winRate => totalGames == 0 ? 0 : (wins / totalGames * 100);

  TeamModel copyWith({
    String? name,
    String? region,
    String? description,
    List<String>? memberIds,
    int? wins,
    int? draws,
    int? losses,
    double? rating,
    TierType? tier,
    int? rankStars,
    int? rankPoints,
    String? logoUrl,
  }) {
    return TeamModel(
      id: id,
      name: name ?? this.name,
      region: region ?? this.region,
      description: description ?? this.description,
      leaderId: leaderId,
      memberIds: memberIds ?? this.memberIds,
      wins: wins ?? this.wins,
      draws: draws ?? this.draws,
      losses: losses ?? this.losses,
      rating: rating ?? this.rating,
      tier: tier ?? this.tier,
      rankStars: rankStars ?? this.rankStars,
      rankPoints: rankPoints ?? this.rankPoints,
      createdAt: createdAt,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }
}

// 유저 모델
class UserModel {
  final String id;
  final String name;
  final String phone;
  final String? teamId;
  final Position? preferredPosition;
  final bool isMercenary;
  final bool isReferee;
  final bool hasRefereeLicense;
  final double mercenaryRating;
  final double refereeRating;
  final int mercenaryGames;
  final int refereeGames;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.teamId,
    this.preferredPosition,
    this.isMercenary = false,
    this.isReferee = false,
    this.hasRefereeLicense = false,
    this.mercenaryRating = 0.0,
    this.refereeRating = 0.0,
    this.mercenaryGames = 0,
    this.refereeGames = 0,
    required this.createdAt,
  });

  int get refereeBasePay => hasRefereeLicense ? 80000 : 50000;

  UserModel copyWith({
    String? name,
    String? phone,
    String? teamId,
    Position? preferredPosition,
    bool? isMercenary,
    bool? isReferee,
    bool? hasRefereeLicense,
    double? mercenaryRating,
    double? refereeRating,
    int? mercenaryGames,
    int? refereeGames,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      teamId: teamId ?? this.teamId,
      preferredPosition: preferredPosition ?? this.preferredPosition,
      isMercenary: isMercenary ?? this.isMercenary,
      isReferee: isReferee ?? this.isReferee,
      hasRefereeLicense: hasRefereeLicense ?? this.hasRefereeLicense,
      mercenaryRating: mercenaryRating ?? this.mercenaryRating,
      refereeRating: refereeRating ?? this.refereeRating,
      mercenaryGames: mercenaryGames ?? this.mercenaryGames,
      refereeGames: refereeGames ?? this.refereeGames,
      createdAt: createdAt,
    );
  }
}

// 경기 모델
class MatchModel {
  final String id;
  final String hostTeamId;
  final String? guestTeamId;
  final String? stadiumId;
  final MatchType type;
  final MatchStatus status;
  final DateTime matchDate;
  final int? hostScore;
  final int? guestScore;
  final bool hostConfirmed;
  final bool guestConfirmed;
  final String? refereeId;
  final double? refereeRatingByHost;
  final double? refereeRatingByGuest;
  final List<String> mercenaryIds;
  final String? description;
  final DateTime createdAt;

  MatchModel({
    required this.id,
    required this.hostTeamId,
    this.guestTeamId,
    this.stadiumId,
    required this.type,
    this.status = MatchStatus.pending,
    required this.matchDate,
    this.hostScore,
    this.guestScore,
    this.hostConfirmed = false,
    this.guestConfirmed = false,
    this.refereeId,
    this.refereeRatingByHost,
    this.refereeRatingByGuest,
    this.mercenaryIds = const [],
    this.description,
    required this.createdAt,
  });

  MatchModel copyWith({
    String? guestTeamId,
    String? stadiumId,
    MatchStatus? status,
    int? hostScore,
    int? guestScore,
    bool? hostConfirmed,
    bool? guestConfirmed,
    String? refereeId,
    double? refereeRatingByHost,
    double? refereeRatingByGuest,
    List<String>? mercenaryIds,
  }) {
    return MatchModel(
      id: id,
      hostTeamId: hostTeamId,
      guestTeamId: guestTeamId ?? this.guestTeamId,
      stadiumId: stadiumId ?? this.stadiumId,
      type: type,
      status: status ?? this.status,
      matchDate: matchDate,
      hostScore: hostScore ?? this.hostScore,
      guestScore: guestScore ?? this.guestScore,
      hostConfirmed: hostConfirmed ?? this.hostConfirmed,
      guestConfirmed: guestConfirmed ?? this.guestConfirmed,
      refereeId: refereeId ?? this.refereeId,
      refereeRatingByHost: refereeRatingByHost ?? this.refereeRatingByHost,
      refereeRatingByGuest: refereeRatingByGuest ?? this.refereeRatingByGuest,
      mercenaryIds: mercenaryIds ?? this.mercenaryIds,
      description: description,
      createdAt: createdAt,
    );
  }
}

// 경기장 모델
class StadiumModel {
  final String id;
  final String name;
  final String address;
  final String region;
  final String registeredById;
  final int capacity;
  final bool hasChangingRoom;
  final bool hasParking;
  final bool hasShower;
  final int hourlyFee;
  final double rating;
  final int reviewCount;
  final DateTime createdAt;

  StadiumModel({
    required this.id,
    required this.name,
    required this.address,
    required this.region,
    required this.registeredById,
    this.capacity = 22,
    this.hasChangingRoom = false,
    this.hasParking = false,
    this.hasShower = false,
    this.hourlyFee = 0,
    this.rating = 0.0,
    this.reviewCount = 0,
    required this.createdAt,
  });
}

// 가입 신청 모델
class JoinRequestModel {
  final String id;
  final String userId;
  final String teamId;
  final JoinStatus status;
  final String? message;
  final DateTime createdAt;

  JoinRequestModel({
    required this.id,
    required this.userId,
    required this.teamId,
    this.status = JoinStatus.pending,
    this.message,
    required this.createdAt,
  });

  JoinRequestModel copyWith({JoinStatus? status}) {
    return JoinRequestModel(
      id: id,
      userId: userId,
      teamId: teamId,
      status: status ?? this.status,
      message: message,
      createdAt: createdAt,
    );
  }
}

// 승급전 모델
class PromotionMatch {
  final String id;
  final String teamId;
  final TierType currentTier;
  final TierType targetTier;
  final int wins;
  final int losses;
  final bool isCompleted;
  final bool isPromoted;
  final DateTime createdAt;

  PromotionMatch({
    required this.id,
    required this.teamId,
    required this.currentTier,
    required this.targetTier,
    this.wins = 0,
    this.losses = 0,
    this.isCompleted = false,
    this.isPromoted = false,
    required this.createdAt,
  });
}
