import type { BooleanLike } from 'tgui-core/react';

export type RoleCategory = {
  name: string;
  color: string;
  is_department: BooleanLike;
  roles: string[];
};

export type BanDraft = {
  key: string;
  ip: string;
  cid: string;
  role: string;
  duration: number | null;
  applies_to_admins: BooleanLike;
  reason: string;
  global_ban: BooleanLike;
  banned_roles: string[];
};

export type BanSearchState = {
  key: string;
  admin_key: string;
  ip: string;
  cid: string;
  status: 'all' | 'active' | 'unbanned' | 'expired';
  page: number;
  total_events: number;
  total_pages: number;
  per_page: number;
};

export type BanRoleEntry = {
  id: number;
  role: string;
  department: string;
  color: string;
  active: BooleanLike;
  unbanned: BooleanLike;
  unbanned_by: string;
  unbanned_datetime: string;
  unbanned_round_id: number | null;
  expired: BooleanLike;
  has_edits: BooleanLike;
};

export type DepartmentSummary = {
  name: string;
  color: string;
  count: number;
  total: number;
  full: BooleanLike;
};

export type BanEvent = {
  event_key: string;
  bantime: string;
  round_id: number | null;
  admin_ckey: string;
  admin_key: string;
  expiration_time: string | null;
  duration_minutes: number | null;
  duration_text: string;
  expired: BooleanLike;
  applies_to_admins: BooleanLike;
  global_ban: BooleanLike;
  server_name: string;
  reason: string;
  key: string;
  ckey: string;
  ip: string;
  cid: string;
  is_server_ban: BooleanLike;
  has_edits: BooleanLike;
  status: 'active' | 'partial' | 'unbanned' | 'expired';
  active_count: number;
  total_count: number;
  ban_ids: number[];
  active_ban_ids: number[];
  unbanned_ban_ids: number[];
  roles: BanRoleEntry[];
  department_summaries: DepartmentSummary[];
};

export type PlayerBanGroup = {
  bucket_key: string;
  ckey: string;
  key: string;
  ip: string;
  cid: string;
  latest_bantime: string;
  active_events: number;
  total_events: number;
  active_roles: number;
  total_roles: number;
  has_active_server_ban: BooleanLike;
  active_ban_ids: number[];
  events: BanEvent[];
};

export type OnlinePlayer = {
  key: string;
  ckey: string;
  ip: string;
  cid: string;
};

export type EditLogEntry = {
  text: string;
  roles: string[];
};

export type BanPanelData = {
  // Static data
  max_reason_length: number;
  intervals: string[];
  role_categories: RoleCategory[];

  // Dynamic data
  active_tab: 'create' | 'manage';
  draft_nonce: number;
  db_connected: BooleanLike;
  status_message: string | null;
  status_is_error: BooleanLike;
  pending_edit_id: number | null;
  edit_log: EditLogEntry[] | null;
  draft: BanDraft;
  search: BanSearchState;
  players: PlayerBanGroup[];
  online_players: OnlinePlayer[];
};
