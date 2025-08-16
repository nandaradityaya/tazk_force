part of 'announcement_bloc.dart';

sealed class AnnouncementState extends Equatable {
  const AnnouncementState();

  @override
  List<Object> get props => [];
}

final class AnnouncementInitial extends AnnouncementState {}

final class AnnouncementLoading extends AnnouncementState {}

final class AnnouncementFailed extends AnnouncementState {
  final String e;
  const AnnouncementFailed(this.e);

  @override
  List<Object> get props => [e];
}

class AnnouncementSuccess extends AnnouncementState {
  final List<AnnouncementModel> announcements;
  const AnnouncementSuccess(this.announcements);
  @override
  List<Object> get props => [announcements];
}
