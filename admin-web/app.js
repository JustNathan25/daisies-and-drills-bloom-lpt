import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY } from './config.js';

const KEEP_LOGGED_IN_KEY = 'bloom_admin_keep_logged_in';

function isKeepLoggedInEnabled() {
  try {
    const saved = window.localStorage.getItem(KEEP_LOGGED_IN_KEY);
    return saved === null ? true : saved === 'true';
  } catch {
    return true;
  }
}

function setKeepLoggedInEnabled(enabled) {
  try {
    window.localStorage.setItem(KEEP_LOGGED_IN_KEY, enabled ? 'true' : 'false');
  } catch {
    // Ignore storage quota / privacy mode errors
  }
}

// Routes Supabase Auth session storage to localStorage when "Keep me logged in"
// is checked, or sessionStorage (auto-clears on browser close) when unchecked.
const adminAuthStorage = {
  getItem(key) {
    try {
      if (isKeepLoggedInEnabled()) {
        return window.localStorage.getItem(key) ?? window.sessionStorage.getItem(key);
      }
      return window.sessionStorage.getItem(key);
    } catch {
      return null;
    }
  },
  setItem(key, value) {
    try {
      if (isKeepLoggedInEnabled()) {
        window.localStorage.setItem(key, value);
        window.sessionStorage.removeItem(key);
      } else {
        window.sessionStorage.setItem(key, value);
        window.localStorage.removeItem(key);
      }
    } catch {
      // Ignore storage errors
    }
  },
  removeItem(key) {
    try {
      window.localStorage.removeItem(key);
      window.sessionStorage.removeItem(key);
    } catch {
      // Ignore storage errors
    }
  },
};

const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: {
    storage: adminAuthStorage,
    persistSession: true,
    autoRefreshToken: true,
    detectSessionInUrl: false,
  },
});

const SECONDARY_MAJORS = [
  'English',
  'Filipino',
  'Mathematics',
  'Biological Science',
  'Physical Science',
  'Social Studies',
  'Values Education',
  'MAPEH',
  'Physical Education',
  'Culture and Arts Education',
  'Agriculture and Fishery Arts',
  'Home Economics',
  'Information and Communication Technology',
  'Industrial Arts',
  'TVTEd',
  'Early Childhood Education',
  'Special Needs Education',
];

const TARGET_QUESTION_GOAL = 1500;

// ==================== Application State ====================
const state = {
  section: 'overview',
  user: null,
  learners: [],
  usersRpcAvailable: true,
  questions: [],
  questionPage: 1,
  questionPageSize: 25,
  selectedQuestionIds: new Set(),
  questionReports: [],
  communityPosts: [],
  communityReports: [],
};

// ==================== DOM References ====================
const el = {
  authView: document.getElementById('auth-view'),
  appView: document.getElementById('app-view'),
  authAlert: document.getElementById('auth-alert'),
  loginForm: document.getElementById('login-form'),
  loginEmail: document.getElementById('login-email'),
  loginPassword: document.getElementById('login-password'),
  loginRemember: document.getElementById('login-remember'),
  loginSubmit: document.getElementById('login-submit'),
  adminEmailLabel: document.getElementById('admin-email-label'),
  logoutBtn: document.getElementById('logout-btn'),
  sidebar: document.getElementById('sidebar'),
  mobileMenuBtn: document.getElementById('mobile-menu-btn'),
  sectionTitle: document.getElementById('section-title'),
  refreshBtn: document.getElementById('refresh-btn'),
  topbarImportBtn: document.getElementById('topbar-import-btn'),
  topbarNewQuestionBtn: document.getElementById('topbar-new-question-btn'),
  navReportsBadge: document.getElementById('nav-reports-badge'),
  navCommunityBadge: document.getElementById('nav-community-badge'),
  toast: document.getElementById('toast'),

  // Overview
  kpiLearners: document.getElementById('kpi-learners'),
  kpiLearnersSub: document.getElementById('kpi-learners-sub'),
  kpiQuestions: document.getElementById('kpi-questions'),
  kpiQuestionsSub: document.getElementById('kpi-questions-sub'),
  kpiReports: document.getElementById('kpi-reports'),
  kpiCommunity: document.getElementById('kpi-community'),
  kpiCommunitySub: document.getElementById('kpi-community-sub'),
  overviewTrackBars: document.getElementById('overview-track-bars'),
  overviewReportsBody: document.getElementById('overview-reports-body'),
  overviewLearnersBody: document.getElementById('overview-learners-body'),

  // Users & Learners
  learnerSearch: document.getElementById('learner-search'),
  learnerTrackFilter: document.getElementById('learner-track-filter'),
  learnerRoleFilter: document.getElementById('learner-role-filter'),
  exportUsersBtn: document.getElementById('export-users-btn'),
  newUserBtn: document.getElementById('new-user-btn'),
  learnersBody: document.getElementById('learners-body'),

  // Create User Modal
  createUserBackdrop: document.getElementById('create-user-modal-backdrop'),
  createUserClose: document.getElementById('create-user-modal-close'),
  createUserCancel: document.getElementById('create-user-cancel'),
  createUserForm: document.getElementById('create-user-form'),
  createUserError: document.getElementById('create-user-error'),
  cuName: document.getElementById('cu-name'),
  cuRole: document.getElementById('cu-role'),
  cuEmail: document.getElementById('cu-email'),
  cuPassword: document.getElementById('cu-password'),
  cuGenPassword: document.getElementById('cu-gen-password'),
  cuLevel: document.getElementById('cu-level'),
  cuMajorField: document.getElementById('cu-major-field'),
  cuMajor: document.getElementById('cu-major'),
  cuEmailConfirm: document.getElementById('cu-email-confirm'),
  createUserSubmit: document.getElementById('create-user-submit'),

  // Questions CMS
  cmsCoverageStrip: document.getElementById('cms-coverage-strip'),
  questionSearch: document.getElementById('question-search'),
  questionSubjectFilter: document.getElementById('question-subject-filter'),
  questionMajorFilter: document.getElementById('question-major-filter'),
  questionStatusFilter: document.getElementById('question-status-filter'),
  questionValidationFilter: document.getElementById('question-validation-filter'),
  exportQuestionsBtn: document.getElementById('export-questions-btn'),
  cmsPageSummary: document.getElementById('cms-page-summary'),
  cmsPageSize: document.getElementById('cms-page-size'),
  cmsPagePrev: document.getElementById('cms-page-prev'),
  cmsPageIndicator: document.getElementById('cms-page-indicator'),
  cmsPageNext: document.getElementById('cms-page-next'),
  cmsBulkBar: document.getElementById('cms-bulk-bar'),
  cmsBulkCount: document.getElementById('cms-bulk-count'),
  bulkPublishBtn: document.getElementById('bulk-publish-btn'),
  bulkArchiveBtn: document.getElementById('bulk-archive-btn'),
  bulkDeleteBtn: document.getElementById('bulk-delete-btn'),
  bulkClearBtn: document.getElementById('bulk-clear-btn'),
  qSelectAll: document.getElementById('q-select-all'),
  questionsBody: document.getElementById('questions-body'),

  // Reports
  reportStatusFilter: document.getElementById('report-status-filter'),
  reportsBody: document.getElementById('reports-body'),

  // Community
  communityReportsBody: document.getElementById('community-reports-body'),
  communitySearch: document.getElementById('community-search'),
  communityTopicFilter: document.getElementById('community-topic-filter'),
  communityPostsBody: document.getElementById('community-posts-body'),

  // Question Create/Edit Modal
  qModalBackdrop: document.getElementById('question-modal-backdrop'),
  qModalTitle: document.getElementById('question-modal-title'),
  qModalClose: document.getElementById('question-modal-close'),
  qModalCancel: document.getElementById('question-modal-cancel'),
  qForm: document.getElementById('question-form'),
  qEditingId: document.getElementById('q-editing-id'),
  qSubject: document.getElementById('q-subject'),
  qStatus: document.getElementById('q-status'),
  qSubcategory: document.getElementById('q-subcategory'),
  qMajorTagField: document.getElementById('q-major-tag-field'),
  qMajorTag: document.getElementById('q-major-tag'),
  qTopic: document.getElementById('q-topic'),
  qBloom: document.getElementById('q-bloom'),
  qExamLevel: document.getElementById('q-exam-level'),
  qCurriculumVersion: document.getElementById('q-curriculum-version'),
  qPathwayChips: document.getElementById('q-pathway-chips'),
  qPathwayIds: document.getElementById('q-pathway-ids'),
  qBlueprintVersion: document.getElementById('q-blueprint-version'),
  qPrompt: document.getElementById('q-prompt'),
  qChoices: [
    document.getElementById('q-choice-0'),
    document.getElementById('q-choice-1'),
    document.getElementById('q-choice-2'),
    document.getElementById('q-choice-3'),
  ],
  qCorrect: document.getElementById('q-correct'),
  qDifficulty: document.getElementById('q-difficulty'),
  qRationale: document.getElementById('q-rationale'),
  qSaveBtn: document.getElementById('question-modal-save'),
  qSaveNextBtn: document.getElementById('question-modal-save-next'),

  // Bulk Import Modal
  importBackdrop: document.getElementById('import-modal-backdrop'),
  importClose: document.getElementById('import-modal-close'),
  importCancel: document.getElementById('import-modal-cancel'),
  importFileInput: document.getElementById('import-file-input'),
  downloadSampleCsvBtn: document.getElementById('download-sample-csv-btn'),
  downloadSampleBtn: document.getElementById('download-sample-json-btn'),
  importSkipDuplicates: document.getElementById('import-skip-duplicates'),
  importJsonText: document.getElementById('import-json-text'),
  importValidationMsg: document.getElementById('import-validation-msg'),
  importSubmitBtn: document.getElementById('import-submit-btn'),

  // Question Preview Drawer
  qPreviewBackdrop: document.getElementById('q-preview-backdrop'),
  qPreviewClose: document.getElementById('q-preview-close'),
  qPreviewTitle: document.getElementById('q-preview-title'),
  qPreviewMeta: document.getElementById('q-preview-meta'),
  qPreviewBody: document.getElementById('q-preview-body'),
  qPreviewFooter: document.getElementById('q-preview-footer'),

  // Learner Management Drawer
  drawerBackdrop: document.getElementById('learner-drawer-backdrop'),
  drawerCloseBtn: document.getElementById('drawer-close-btn'),
  drawerLearnerName: document.getElementById('drawer-learner-name'),
  drawerLearnerMeta: document.getElementById('drawer-learner-meta'),
  drawerBody: document.getElementById('drawer-body'),
};

// ==================== Helpers ====================
function escapeHtml(value) {
  return String(value ?? '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
}

function getRestrictionStatus(userRow) {
  if (!userRow || !userRow.banned_until) return { kind: 'active' };
  const until = new Date(userRow.banned_until);
  if (Number.isNaN(until.getTime()) || until.getTime() <= Date.now()) {
    return { kind: 'active' };
  }
  if (until.getUTCFullYear() >= 9000) {
    return { kind: 'banned', until };
  }
  return { kind: 'suspended', until };
}

function formatDateTime(iso) {
  if (!iso) return '—';
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return '—';
  return d.toLocaleString('en-PH', {
    month: 'short',
    day: 'numeric',
    year: 'numeric',
    hour: 'numeric',
    minute: '2-digit',
  });
}

function formatDate(iso) {
  if (!iso) return '—';
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return '—';
  return d.toLocaleDateString('en-PH', {
    month: 'short',
    day: 'numeric',
    year: 'numeric',
  });
}

function formatRelative(iso) {
  if (!iso) return '—';
  const diffSec = Math.floor((Date.now() - new Date(iso).getTime()) / 1000);
  if (diffSec < 60) return 'Just now';
  if (diffSec < 3600) return `${Math.floor(diffSec / 60)}m ago`;
  if (diffSec < 86400) return `${Math.floor(diffSec / 3600)}h ago`;
  return formatDate(iso);
}

let toastTimer = null;
function showToast(message) {
  el.toast.textContent = message;
  el.toast.classList.remove('hidden');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => el.toast.classList.add('hidden'), 3200);
}

function showAuthError(htmlMessage) {
  el.authAlert.innerHTML = htmlMessage;
  el.authAlert.classList.remove('hidden');
}

function clearAuthError() {
  el.authAlert.classList.add('hidden');
  el.authAlert.innerHTML = '';
}

function statusBadge(status) {
  const s = (status || '').toLowerCase();
  if (s === 'published' || s === 'resolved' || s === 'done') {
    return `<span class="badge badge-success">${escapeHtml(status)}</span>`;
  }
  if (s === 'open' || s === 'in_review') {
    return `<span class="badge badge-warn">${escapeHtml(status)}</span>`;
  }
  if (s === 'archived' || s === 'dismissed') {
    return `<span class="badge badge-neutral">${escapeHtml(status)}</span>`;
  }
  return `<span class="badge badge-info">${escapeHtml(status || 'draft')}</span>`;
}

function triggerDownload(filename, content, mimeType) {
  const blob = new Blob([content], { type: mimeType });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  URL.revokeObjectURL(url);
}

// ==================== Auth & Admin Allowlist Check ====================
async function verifyAdminAccess(user) {
  if (!user || !user.email) return false;
  if (user.app_metadata?.role === 'admin') return true;

  const { data, error } = await supabase
    .from('admin_users')
    .select('email, role')
    .ilike('email', user.email)
    .maybeSingle();

  if (error) {
    if (error.code === '42P01' || error.code === 'PGRST205') {
      showAuthError(
        'Admin RBAC migration not yet applied. Run <code>supabase/migrations/20261206_admin_portal_rbac.sql</code> in Supabase SQL Editor first.'
      );
      return false;
    }
    throw error;
  }

  if (!data) {
    showAuthError(
      `Account <strong>${escapeHtml(user.email)}</strong> is not an authorized admin. Add it in Supabase SQL Editor:<code>INSERT INTO public.admin_users (email) VALUES ('${escapeHtml(user.email)}') ON CONFLICT (email) DO NOTHING;</code>`
    );
    return false;
  }
  return true;
}

async function enterAdminPortal(user) {
  state.user = user;
  el.adminEmailLabel.textContent = user.email || 'Admin';
  el.authView.classList.add('hidden');
  el.appView.classList.remove('hidden');
  await refreshAllData();
}

function exitToAuth() {
  state.user = null;
  el.appView.classList.add('hidden');
  el.authView.classList.remove('hidden');
}

// ==================== Data Loading (100% Live Supabase) ====================
async function fetchAllUsers() {
  // Prefer full auth+profile RPC if 20261206_admin_user_management.sql has been run
  const rpcRes = await supabase.rpc('admin_list_users');
  if (!rpcRes.error && Array.isArray(rpcRes.data)) {
    state.usersRpcAvailable = true;
    return rpcRes.data;
  }

  // Fallback to user_profiles if RPC isn't installed yet
  state.usersRpcAvailable = false;
  const fallback = await supabase
    .from('user_profiles')
    .select(
      'user_id,learner_name,lpt_level,major,streak_days,drills_completed,daily_question_goal,survey_completed,updated_at'
    )
    .order('updated_at', { ascending: false })
    .limit(300);

  return (fallback.data || []).map((p) => ({
    ...p,
    email: null,
    email_confirmed: true,
    created_at: p.updated_at,
    last_sign_in_at: p.updated_at,
    is_admin: false,
    admin_role: 'learner',
  }));
}

async function fetchAllQuestions() {
  const pageSize = 1000;
  const all = [];
  let from = 0;
  while (true) {
    const { data, error } = await supabase
      .from('lpt_questions')
      .select('*')
      .order('updated_at', { ascending: false })
      .range(from, from + pageSize - 1);
    if (error) throw error;
    if (!data || data.length === 0) break;
    all.push(...data);
    if (data.length < pageSize) break;
    from += pageSize;
  }
  return all;
}

async function refreshAllData() {
  el.refreshBtn.disabled = true;
  el.refreshBtn.textContent = 'Refreshing...';

  try {
    const [
      learners,
      questions,
      reportsRes,
      postsRes,
      commReportsRes,
    ] = await Promise.all([
      fetchAllUsers(),
      fetchAllQuestions(),
      supabase
        .from('question_reports')
        .select('id,user_id,question_id,reason,details,status,created_at')
        .order('created_at', { ascending: false })
        .limit(150),
      supabase
        .from('community_posts')
        .select(
          'id,user_id,author_name,author_track,topic,body,likes_count,comments_count,created_at'
        )
        .order('created_at', { ascending: false })
        .limit(150),
      supabase
        .from('community_reports')
        .select('id,post_id,comment_id,reporter_id,reason,created_at')
        .order('created_at', { ascending: false })
        .limit(100),
    ]);

    state.learners = learners;
    state.questions = questions || [];
    state.questionReports = reportsRes.data || [];
    state.communityPosts = postsRes.data || [];
    state.communityReports = commReportsRes.data || [];

    // Drop any stale selected question IDs
    const validIds = new Set(state.questions.map((q) => q.id));
    for (const id of Array.from(state.selectedQuestionIds)) {
      if (!validIds.has(id)) state.selectedQuestionIds.delete(id);
    }

    renderBadges();
    renderOverview();
    renderLearners();
    renderCmsCoverage();
    renderQuestions();
    renderQuestionReports();
    renderCommunity();
  } catch (err) {
    showToast(`Failed to load data: ${err.message || err}`);
  } finally {
    el.refreshBtn.disabled = false;
    el.refreshBtn.textContent = 'Refresh';
  }
}

// ==================== Filtered Data Selectors ====================
function getFilteredLearners() {
  const q = el.learnerSearch.value.trim().toLowerCase();
  const trackFilter = el.learnerTrackFilter.value;
  const roleFilter = el.learnerRoleFilter.value;

  return state.learners.filter((l) => {
    const rest = getRestrictionStatus(l);
    if (trackFilter !== 'all' && (l.is_admin || l.lpt_level !== trackFilter)) return false;
    if (roleFilter === 'admin' && !l.is_admin) return false;
    if (roleFilter === 'learner' && l.is_admin) return false;
    if (roleFilter === 'restricted' && rest.kind === 'active') return false;
    if (roleFilter === 'unverified' && (l.is_admin || l.email_confirmed)) return false;
    if (!q) return true;
    return (
      (l.learner_name || '').toLowerCase().includes(q) ||
      (l.email || '').toLowerCase().includes(q) ||
      (l.major || '').toLowerCase().includes(q)
    );
  });
}

function getFilteredQuestions() {
  const q = el.questionSearch.value.trim().toLowerCase();
  const subj = el.questionSubjectFilter.value;
  const major = el.questionMajorFilter.value;
  const status = el.questionStatusFilter.value;
  const validation = el.questionValidationFilter?.value || 'all';

  return state.questions.filter((item) => {
    if (subj !== 'all' && item.subject_name !== subj) return false;
    if (major !== 'all' && item.major_tag !== major) return false;
    if (status !== 'all' && item.review_status !== status) return false;
    const isValidated = Boolean(
      item.blueprint_version && String(item.blueprint_version).trim()
    );
    if (validation === 'validated' && !isValidated) return false;
    if (validation === 'unvalidated' && isValidated) return false;
    if (!q) return true;
    return (
      (item.id || '').toLowerCase().includes(q) ||
      (item.prompt || '').toLowerCase().includes(q) ||
      (item.topic || '').toLowerCase().includes(q) ||
      (item.sub_category || '').toLowerCase().includes(q) ||
      (item.major_tag || '').toLowerCase().includes(q)
    );
  });
}

// ==================== Renderers ====================
function renderBadges() {
  const openQReports = state.questionReports.filter(
    (r) => (r.status || 'open') === 'open'
  ).length;
  el.navReportsBadge.textContent = String(openQReports);
  el.navReportsBadge.classList.toggle('hidden', openQReports === 0);

  const commReports = state.communityReports.length;
  el.navCommunityBadge.textContent = String(commReports);
  el.navCommunityBadge.classList.toggle('hidden', commReports === 0);
}

function renderOverview() {
  const totalLearners = state.learners.length;
  const completedOnboarding = state.learners.filter(
    (l) => l.survey_completed
  ).length;
  const publishedQs = state.questions.filter(
    (q) => q.review_status === 'published'
  ).length;
  const openReports = state.questionReports.filter(
    (r) => (r.status || 'open') === 'open'
  );

  el.kpiLearners.textContent = String(totalLearners);
  el.kpiLearnersSub.textContent = `${completedOnboarding} completed onboarding`;

  el.kpiQuestions.textContent = String(publishedQs);
  el.kpiQuestionsSub.textContent = `${state.questions.length} total CMS items`;

  el.kpiReports.textContent = String(openReports.length);

  el.kpiCommunity.textContent = String(state.communityPosts.length);
  el.kpiCommunitySub.textContent = `${state.communityReports.length} open community reports`;

  if (totalLearners === 0) {
    el.overviewTrackBars.innerHTML =
      '<div class="empty-state">No learner profiles synced yet.</div>';
  } else {
    const elemCount = state.learners.filter(
      (l) => l.lpt_level === 'elementary'
    ).length;
    const secCount = totalLearners - elemCount;
    const elemPct = Math.round((elemCount / totalLearners) * 100);
    const secPct = 100 - elemPct;

    el.overviewTrackBars.innerHTML = `
      <div class="bar-row">
        <div class="bar-meta">
          <strong>Secondary (BSEd / BTLEd)</strong>
          <span class="mono">${secCount} (${secPct}%)</span>
        </div>
        <div class="bar-track"><div class="bar-fill accent" style="width:${secPct}%"></div></div>
      </div>
      <div class="bar-row">
        <div class="bar-meta">
          <strong>Elementary (BEEd / BECEd)</strong>
          <span class="mono">${elemCount} (${elemPct}%)</span>
        </div>
        <div class="bar-track"><div class="bar-fill" style="width:${elemPct}%"></div></div>
      </div>
    `;
  }

  if (openReports.length === 0) {
    el.overviewReportsBody.innerHTML =
      '<tr><td colspan="3" class="empty-state">No open question reports.</td></tr>';
  } else {
    el.overviewReportsBody.innerHTML = openReports
      .slice(0, 5)
      .map(
        (r) => `
      <tr>
        <td class="mono">${escapeHtml(r.question_id)}</td>
        <td>
          <div class="cell-title">${escapeHtml(r.reason)}</div>
          ${r.details ? `<div class="cell-sub">${escapeHtml(r.details)}</div>` : ''}
        </td>
        <td>${formatRelative(r.created_at)}</td>
      </tr>`
      )
      .join('');
  }

  if (totalLearners === 0) {
    el.overviewLearnersBody.innerHTML =
      '<tr><td colspan="5" class="empty-state">No users yet.</td></tr>';
  } else {
    el.overviewLearnersBody.innerHTML = state.learners
      .slice(0, 8)
      .map((l) => {
        const track =
          l.lpt_level === 'elementary'
            ? 'Elementary (BEEd)'
            : `Secondary • ${l.major || 'General'}`;
        return `
        <tr class="clickable-row" data-learner-id="${escapeHtml(l.user_id)}">
          <td>
            <div class="cell-title">${escapeHtml(l.learner_name || 'Future Teacher')}</div>
            ${l.email ? `<div class="cell-sub">${escapeHtml(l.email)}</div>` : ''}
          </td>
          <td>${escapeHtml(track)}</td>
          <td class="mono">${l.streak_days ?? 0}d</td>
          <td class="mono">${l.drills_completed ?? 0}</td>
          <td>${l.survey_completed ? '<span class="badge badge-success">Completed</span>' : '<span class="badge badge-neutral">Pending</span>'}</td>
        </tr>`;
      })
      .join('');
  }
}

function renderLearners() {
  const filtered = getFilteredLearners();

  const noticeRow = !state.usersRpcAvailable
    ? `<tr><td colspan="6"><div class="alert alert-info" style="margin:0;">Run <code>supabase/migrations/20261206_admin_user_management.sql</code> in Supabase SQL Editor to see user emails, verification status, and enable profile/role editing.</div></td></tr>`
    : '';

  if (filtered.length === 0) {
    el.learnersBody.innerHTML =
      noticeRow +
      '<tr><td colspan="6" class="empty-state">No matching users found.</td></tr>';
    return;
  }

  el.learnersBody.innerHTML =
    noticeRow +
    filtered
      .map((l) => {
        const isAdmin = Boolean(l.is_admin);
        const displayName =
          l.learner_name || (isAdmin ? 'Bloom LPT Admin' : 'Future Teacher');
        const track = isAdmin
          ? 'Admin Portal • Full Access'
          : l.lpt_level === 'elementary'
            ? l.major && l.major !== 'Generalist'
              ? `Elementary • ${l.major}`
              : 'Elementary (BEEd)'
            : `Secondary • ${l.major || 'General'}`;
        const rest = getRestrictionStatus(l);
        const roleBadge = isAdmin
          ? '<span class="badge badge-info">Admin</span>'
          : '<span class="badge badge-neutral">Learner</span>';
        const statusFlag =
          rest.kind === 'banned'
            ? ' <span class="badge badge-danger">Banned</span>'
            : rest.kind === 'suspended'
              ? ` <span class="badge badge-warn" title="Until ${escapeHtml(formatDateTime(l.banned_until))}">Suspended</span>`
              : isAdmin || l.email_confirmed
                ? ' <span class="badge badge-success">Verified</span>'
                : l.email
                  ? ' <span class="badge badge-warn">Unverified</span>'
                  : '';
        const progressCell = isAdmin
          ? '<span class="cell-sub" style="margin:0;">Staff Account</span>'
          : `${l.streak_days ?? 0}d • ${l.drills_completed ?? 0} drills`;
        return `
        <tr>
          <td>
            <div class="cell-title">${escapeHtml(displayName)}</div>
            <div class="cell-sub">${escapeHtml(l.email || l.user_id)}</div>
          </td>
          <td>${roleBadge}${statusFlag}</td>
          <td>${escapeHtml(track)}</td>
          <td class="${isAdmin ? '' : 'mono'}">${progressCell}</td>
          <td>${formatRelative(l.last_sign_in_at || l.updated_at)}</td>
          <td>
            <button type="button" class="btn btn-sm" data-learner-id="${escapeHtml(l.user_id)}">Manage</button>
          </td>
        </tr>`;
      })
      .join('');
}

function renderCmsCoverage() {
  const total = state.questions.length;
  const profEd = state.questions.filter((q) => q.subject_name === 'profEd').length;
  const genEd = state.questions.filter((q) => q.subject_name === 'genEd').length;
  const spec = state.questions.filter((q) => q.subject_name === 'specialization').length;
  const validated = state.questions.filter(
    (q) => q.blueprint_version && String(q.blueprint_version).trim()
  ).length;
  const pct = Math.min(100, Math.round((total / TARGET_QUESTION_GOAL) * 100));
  const current = el.questionSubjectFilter.value;

  el.cmsCoverageStrip.innerHTML = `
    <div class="target-progress-card">
      <div class="target-progress-head">
        <strong>Question Bank Goal: ${total.toLocaleString()} / ${TARGET_QUESTION_GOAL.toLocaleString()} (${pct}%)</strong>
        <span class="cell-sub">${validated} expert-validated • ${Math.max(0, total - validated)} awaiting review</span>
      </div>
      <div class="target-progress-track">
        <div class="target-progress-fill" style="width:${pct}%"></div>
      </div>
    </div>
    <button type="button" class="coverage-card ${current === 'all' ? 'active' : ''}" data-cms-filter="all">
      <small>All CMS Questions</small>
      <strong>${total}</strong>
    </button>
    <button type="button" class="coverage-card ${current === 'profEd' ? 'active' : ''}" data-cms-filter="profEd">
      <small>ProfEd</small>
      <strong>${profEd}</strong>
    </button>
    <button type="button" class="coverage-card ${current === 'genEd' ? 'active' : ''}" data-cms-filter="genEd">
      <small>GenEd</small>
      <strong>${genEd}</strong>
    </button>
    <button type="button" class="coverage-card ${current === 'specialization' ? 'active' : ''}" data-cms-filter="specialization">
      <small>Specialization (Majors)</small>
      <strong>${spec}</strong>
    </button>
  `;
}

function updateBulkBar() {
  const count = state.selectedQuestionIds.size;
  el.cmsBulkCount.textContent = `${count} selected`;
  el.cmsBulkBar.classList.toggle('hidden', count === 0);
}

function renderQuestions() {
  const filtered = getFilteredQuestions();
  updateBulkBar();

  const total = filtered.length;
  const pageSize = state.questionPageSize || 25;
  const totalPages = Math.max(1, Math.ceil(total / pageSize));
  if (state.questionPage > totalPages) state.questionPage = totalPages;
  if (state.questionPage < 1) state.questionPage = 1;

  const startIdx = (state.questionPage - 1) * pageSize;
  const pageRows = filtered.slice(startIdx, startIdx + pageSize);

  if (el.cmsPageSummary) {
    el.cmsPageSummary.textContent =
      total === 0
        ? 'Showing 0 questions'
        : `Showing ${startIdx + 1}–${startIdx + pageRows.length} of ${total} questions`;
  }
  if (el.cmsPageIndicator) {
    el.cmsPageIndicator.textContent = `${state.questionPage} / ${totalPages}`;
  }
  if (el.cmsPagePrev) el.cmsPagePrev.disabled = state.questionPage <= 1;
  if (el.cmsPageNext) el.cmsPageNext.disabled = state.questionPage >= totalPages;

  if (total === 0) {
    el.qSelectAll.checked = false;
    el.questionsBody.innerHTML =
      '<tr><td colspan="6" class="empty-state">No CMS questions match this filter. Click "+ New Question" or "Bulk Import (CSV / JSON)" to add items.</td></tr>';
    return;
  }

  const allSelected =
    pageRows.length > 0 &&
    pageRows.every((q) => state.selectedQuestionIds.has(q.id));
  el.qSelectAll.checked = allSelected;

  el.questionsBody.innerHTML = pageRows
    .map((item) => {
      const subjectLabel =
        item.subject_name === 'specialization'
          ? `Major • ${item.major_tag || 'General'}`
          : item.subject_name === 'profEd'
            ? 'ProfEd'
            : 'GenEd';
      const checked = state.selectedQuestionIds.has(item.id) ? 'checked' : '';
      const validatedTag =
        item.blueprint_version && String(item.blueprint_version).trim()
          ? ' • Validated'
          : '';
      const status = item.review_status || 'draft';

      return `
      <tr>
        <td class="checkbox-col">
          <input type="checkbox" data-select-q="${escapeHtml(item.id)}" ${checked} />
        </td>
        <td>
          <div class="mono cell-title">${escapeHtml(item.id)}</div>
          <div class="cell-sub">${escapeHtml(item.topic || item.sub_category)}${validatedTag}</div>
        </td>
        <td><span class="badge badge-info">${escapeHtml(subjectLabel)}</span></td>
        <td class="clickable-row" data-preview-q="${escapeHtml(item.id)}">
          <div class="cell-title">${escapeHtml(item.prompt)}</div>
          <div class="cell-sub">Key: ${['A', 'B', 'C', 'D'][item.correct_index] || 'A'} • ${escapeHtml(item.bloom_level)} • Click to preview</div>
        </td>
        <td>
          <select class="inline-status-select" data-inline-status-q="${escapeHtml(item.id)}" aria-label="Change review status">
            <option value="published" ${status === 'published' ? 'selected' : ''}>Published</option>
            <option value="in_review" ${status === 'in_review' ? 'selected' : ''}>In Review</option>
            <option value="draft" ${status === 'draft' ? 'selected' : ''}>Draft</option>
            <option value="archived" ${status === 'archived' ? 'selected' : ''}>Archived</option>
          </select>
        </td>
        <td>
          <div class="actions-cell">
            <button type="button" class="btn btn-sm" data-edit-q="${escapeHtml(item.id)}">Edit</button>
            <button type="button" class="btn btn-sm" data-dup-q="${escapeHtml(item.id)}">Duplicate</button>
            <button type="button" class="btn btn-danger btn-sm" data-delete-q="${escapeHtml(item.id)}">Delete</button>
          </div>
        </td>
      </tr>`;
    })
    .join('');
}

function renderQuestionReports() {
  const statusFilter = el.reportStatusFilter.value;
  const filtered = state.questionReports.filter((r) => {
    const s = r.status || 'open';
    return statusFilter === 'all' || s === statusFilter;
  });

  if (filtered.length === 0) {
    el.reportsBody.innerHTML =
      '<tr><td colspan="5" class="empty-state">No question reports in this view.</td></tr>';
    return;
  }

  el.reportsBody.innerHTML = filtered
    .map((r) => {
      const s = r.status || 'open';
      return `
      <tr>
        <td class="mono cell-title">${escapeHtml(r.question_id)}</td>
        <td>
          <div class="cell-title">${escapeHtml(r.reason)}</div>
          ${r.details ? `<div class="cell-sub">${escapeHtml(r.details)}</div>` : ''}
        </td>
        <td>${statusBadge(s)}</td>
        <td>${formatRelative(r.created_at)}</td>
        <td>
          <div class="actions-cell">
            ${s !== 'resolved' ? `<button type="button" class="btn btn-sm" data-report-status="${escapeHtml(r.id)}" data-status="resolved">Resolve</button>` : ''}
            ${s !== 'dismissed' ? `<button type="button" class="btn btn-sm" data-report-status="${escapeHtml(r.id)}" data-status="dismissed">Dismiss</button>` : ''}
            <button type="button" class="btn btn-danger btn-sm" data-delete-report="${escapeHtml(r.id)}">Delete</button>
          </div>
        </td>
      </tr>`;
    })
    .join('');
}

function renderCommunity() {
  if (state.communityReports.length === 0) {
    el.communityReportsBody.innerHTML =
      '<tr><td colspan="4" class="empty-state">No open community reports.</td></tr>';
  } else {
    const postById = new Map(state.communityPosts.map((p) => [p.id, p]));
    el.communityReportsBody.innerHTML = state.communityReports
      .map((r) => {
        const post = r.post_id ? postById.get(r.post_id) : null;
        const preview = post
          ? `${post.author_name}: "${post.body.slice(0, 90)}"`
          : r.post_id
            ? `Post ${r.post_id.slice(0, 8)}...`
            : `Comment ${(r.comment_id || '').slice(0, 8)}...`;
        return `
        <tr>
          <td class="cell-title">${escapeHtml(r.reason)}</td>
          <td>${escapeHtml(preview)}</td>
          <td>${formatRelative(r.created_at)}</td>
          <td>
            <div class="actions-cell">
              ${r.post_id ? `<button type="button" class="btn btn-danger btn-sm" data-delete-post="${escapeHtml(r.post_id)}">Delete Post</button>` : ''}
              <button type="button" class="btn btn-sm" data-dismiss-comm-report="${escapeHtml(r.id)}">Dismiss Report</button>
            </div>
          </td>
        </tr>`;
      })
      .join('');
  }

  const q = el.communitySearch.value.trim().toLowerCase();
  const topic = el.communityTopicFilter.value;
  const filtered = state.communityPosts.filter((p) => {
    if (topic !== 'all' && p.topic !== topic) return false;
    if (!q) return true;
    return (
      (p.author_name || '').toLowerCase().includes(q) ||
      (p.body || '').toLowerCase().includes(q)
    );
  });

  if (filtered.length === 0) {
    el.communityPostsBody.innerHTML =
      '<tr><td colspan="5" class="empty-state">No community threads found.</td></tr>';
    return;
  }

  el.communityPostsBody.innerHTML = filtered
    .map(
      (p) => `
      <tr>
        <td>
          <div class="cell-title">${escapeHtml(p.author_name)}</div>
          <div class="cell-sub">${escapeHtml(p.author_track)} • ${formatRelative(p.created_at)}</div>
        </td>
        <td><span class="badge badge-info">${escapeHtml(p.topic)}</span></td>
        <td>${escapeHtml(p.body)}</td>
        <td class="mono">${p.likes_count ?? 0} likes • ${p.comments_count ?? 0} replies</td>
        <td>
          <button type="button" class="btn btn-danger btn-sm" data-delete-post="${escapeHtml(p.id)}">Delete</button>
        </td>
      </tr>`
    )
    .join('');
}

// ==================== Question Preview Drawer ====================
function openQuestionPreview(questionId) {
  const q = state.questions.find((item) => item.id === questionId);
  if (!q) return;

  const letters = ['A', 'B', 'C', 'D'];
  const choices = Array.isArray(q.choices) ? q.choices : [];
  el.qPreviewTitle.textContent = q.id;
  el.qPreviewMeta.textContent = `${q.subject_name}${q.major_tag ? ` • ${q.major_tag}` : ''} • ${q.topic} • ${q.bloom_level}`;

  el.qPreviewBody.innerHTML = `
    <div style="margin-bottom:12px;">${statusBadge(q.review_status)} <span class="badge badge-neutral">${escapeHtml(q.difficulty || 'moderate')}</span></div>
    <p style="font-size:15px;font-weight:600;margin:0 0 14px;">${escapeHtml(q.prompt)}</p>
    ${choices
      .map(
        (c, i) => `
      <div class="preview-choice ${i === q.correct_index ? 'correct' : ''}">
        <span class="mono"><strong>${letters[i]}.</strong></span>
        <span>${escapeHtml(c)}</span>
      </div>`
      )
      .join('')}
    <div class="preview-rationale">
      <strong>Official PRC Rationale:</strong><br />
      ${escapeHtml(q.rationale)}
    </div>
  `;

  el.qPreviewFooter.innerHTML = `
    <button type="button" class="btn btn-sm" data-dup-q="${escapeHtml(q.id)}">Duplicate</button>
    <button type="button" class="btn btn-primary btn-sm" data-edit-q="${escapeHtml(q.id)}">Edit Question</button>
  `;
  el.qPreviewBackdrop.classList.remove('hidden');
}

function syncQuestionFormVisibility() {
  const isSpec = el.qSubject.value === 'specialization';
  if (el.qMajorTagField) {
    el.qMajorTagField.classList.toggle('hidden', !isSpec);
  }
  if (!isSpec) {
    el.qMajorTag.value = '';
  }
}

function setSelectedPathwayChips(pathwayList) {
  const normalized = new Set(
    (Array.isArray(pathwayList) ? pathwayList : [])
      .map((s) => String(s).trim().toLowerCase())
      .filter(Boolean)
  );
  if (el.qPathwayChips) {
    el.qPathwayChips.querySelectorAll('[data-pathway-chip]').forEach((btn) => {
      const code = btn.dataset.pathwayChip;
      const active =
        normalized.has(code) ||
        Array.from(normalized).some((p) => p.startsWith(`${code}_`));
      btn.classList.toggle('active', active);
    });
  }
  syncPathwayChipsToHiddenInput();
}

function syncPathwayChipsToHiddenInput() {
  if (!el.qPathwayChips) return;
  const active = Array.from(
    el.qPathwayChips.querySelectorAll('.pathway-chip.active')
  ).map((btn) => btn.dataset.pathwayChip);
  el.qPathwayIds.value = active.join(', ');
}

// ==================== Question Create / Edit / Duplicate Modal ====================
function openQuestionModal(existing = null, isDuplicate = false) {
  el.qPreviewBackdrop.classList.add('hidden');
  el.qForm.reset();
  if (existing) {
    el.qModalTitle.textContent = isDuplicate
      ? `Duplicate Question (from ${existing.id})`
      : `Edit Question (${existing.id})`;
    el.qEditingId.value = isDuplicate ? '' : existing.id;
    el.qSubject.value = existing.subject_name || 'profEd';
    el.qStatus.value = isDuplicate ? 'draft' : existing.review_status || 'published';
    el.qSubcategory.value = existing.sub_category || '';
    el.qMajorTag.value = existing.major_tag || '';
    el.qTopic.value = existing.topic || '';
    el.qBloom.value = existing.bloom_level || 'apply';
    el.qExamLevel.value = existing.exam_level || '';
    el.qCurriculumVersion.value = existing.curriculum_version || '';
    setSelectedPathwayChips(existing.pathway_id);
    el.qBlueprintVersion.value = existing.blueprint_version || '';
    el.qDifficulty.value = existing.difficulty || 'moderate';
    el.qPrompt.value = existing.prompt || '';
    const choices = Array.isArray(existing.choices) ? existing.choices : [];
    el.qChoices.forEach((input, idx) => {
      input.value = choices[idx] || '';
    });
    el.qCorrect.value = String(existing.correct_index ?? 0);
    el.qRationale.value = existing.rationale || '';
  } else {
    el.qModalTitle.textContent = 'New LPT Question';
    el.qEditingId.value = '';
    el.qSubject.value =
      el.questionSubjectFilter.value !== 'all'
        ? el.questionSubjectFilter.value
        : 'profEd';
    el.qMajorTag.value =
      el.questionMajorFilter.value !== 'all'
        ? el.questionMajorFilter.value
        : '';
    el.qStatus.value = 'published';
    el.qBloom.value = 'apply';
    el.qExamLevel.value = '';
    el.qCurriculumVersion.value = '';
    setSelectedPathwayChips([]);
    el.qBlueprintVersion.value = '';
    el.qDifficulty.value = 'moderate';
    el.qCorrect.value = '0';
  }
  syncQuestionFormVisibility();
  el.qModalBackdrop.classList.remove('hidden');
}

function closeQuestionModal() {
  el.qModalBackdrop.classList.add('hidden');
}

async function saveQuestion({ addNext = false } = {}) {
  if (!el.qForm.reportValidity()) return;
  el.qSaveBtn.disabled = true;
  if (el.qSaveNextBtn) el.qSaveNextBtn.disabled = true;
  el.qSaveBtn.textContent = 'Saving...';

  syncPathwayChipsToHiddenInput();
  const existingId = el.qEditingId.value.trim();
  const subject = el.qSubject.value;
  const generatedId = `cms_${subject}_${Date.now()}`;
  const pathwayIds = el.qPathwayIds.value
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);

  const payload = {
    id: existingId || generatedId,
    subject_name: subject,
    sub_category: el.qSubcategory.value.trim(),
    major_tag:
      subject === 'specialization' && el.qMajorTag.value
        ? el.qMajorTag.value
        : null,
    topic: el.qTopic.value.trim(),
    bloom_level: el.qBloom.value,
    difficulty: el.qDifficulty.value,
    review_status: el.qStatus.value,
    pathway_id: pathwayIds.length > 0 ? pathwayIds : null,
    exam_level: el.qExamLevel.value || null,
    curriculum_version: el.qCurriculumVersion.value || null,
    blueprint_version: el.qBlueprintVersion.value.trim() || null,
    prompt: el.qPrompt.value.trim(),
    choices: el.qChoices.map((i) => i.value.trim()),
    correct_index: Number(el.qCorrect.value),
    rationale: el.qRationale.value.trim(),
    updated_at: new Date().toISOString(),
  };

  try {
    const { error } = await supabase
      .from('lpt_questions')
      .upsert(payload, { onConflict: 'id' });
    if (error) throw error;
    await refreshAllData();
    if (addNext) {
      // Preserve Subject, Specialization, Sub-Category, Exam Level, Curriculum & Pathways
      el.qModalTitle.textContent = 'New LPT Question';
      el.qEditingId.value = '';
      el.qPrompt.value = '';
      el.qChoices.forEach((i) => (i.value = ''));
      el.qCorrect.value = '0';
      el.qRationale.value = '';
      el.qPrompt.focus();
      showToast('Saved! Ready for the next question.');
    } else {
      closeQuestionModal();
      showToast(existingId ? 'Question updated.' : 'Question saved to CMS.');
    }
  } catch (err) {
    showToast(`Save failed: ${err.message || err}`);
  } finally {
    el.qSaveBtn.disabled = false;
    if (el.qSaveNextBtn) el.qSaveNextBtn.disabled = false;
    el.qSaveBtn.textContent = 'Save Question';
  }
}

async function handleQuestionSave(event) {
  event.preventDefault();
  await saveQuestion({ addNext: false });
}

// ==================== Bulk Import (CSV / JSON) + Duplicate Detector ====================
function normalizePromptKey(text) {
  return String(text || '')
    .toLowerCase()
    .replace(/\s+/g, ' ')
    .trim();
}

function parseCsvRows(csvText) {
  const rows = [];
  let row = [];
  let cell = '';
  let inQuotes = false;
  for (let i = 0; i < csvText.length; i++) {
    const ch = csvText[i];
    if (inQuotes) {
      if (ch === '"' && csvText[i + 1] === '"') {
        cell += '"';
        i++;
      } else if (ch === '"') {
        inQuotes = false;
      } else {
        cell += ch;
      }
    } else if (ch === '"') {
      inQuotes = true;
    } else if (ch === ',') {
      row.push(cell);
      cell = '';
    } else if (ch === '\r') {
      // skip CR
    } else if (ch === '\n') {
      row.push(cell);
      if (row.some((c) => c.trim() !== '')) rows.push(row);
      row = [];
      cell = '';
    } else {
      cell += ch;
    }
  }
  if (cell.length > 0 || row.length > 0) {
    row.push(cell);
    if (row.some((c) => c.trim() !== '')) rows.push(row);
  }
  if (rows.length < 2) return [];
  const headers = rows[0].map((h) => h.trim().toLowerCase());
  return rows.slice(1).map((cols) => {
    const obj = {};
    headers.forEach((h, idx) => {
      obj[h] = (cols[idx] ?? '').trim();
    });
    const choices = [
      obj.choice_a ?? obj.choice_0 ?? '',
      obj.choice_b ?? obj.choice_1 ?? '',
      obj.choice_c ?? obj.choice_2 ?? '',
      obj.choice_d ?? obj.choice_3 ?? '',
    ];
    let correct = Number(obj.correct_index);
    if (Number.isNaN(correct)) {
      const letter = String(obj.correct_answer || obj.correct_index || '').toUpperCase();
      correct = ['A', 'B', 'C', 'D'].indexOf(letter);
    }
    return {
      id: obj.id || undefined,
      subject_name: obj.subject_name || 'profEd',
      sub_category: obj.sub_category || 'General',
      major_tag: obj.major_tag || null,
      topic: obj.topic || 'General',
      bloom_level: obj.bloom_level || 'apply',
      difficulty: obj.difficulty || 'moderate',
      review_status: obj.review_status || 'published',
      pathway_id: obj.pathway_id || '',
      exam_level: obj.exam_level || null,
      curriculum_version: obj.curriculum_version || null,
      blueprint_version: obj.blueprint_version || null,
      prompt: obj.prompt || '',
      choices,
      correct_index: correct,
      rationale: obj.rationale || '',
    };
  });
}

function validateImportJson() {
  const raw = el.importJsonText.value.trim();
  if (!raw) {
    el.importValidationMsg.textContent = '';
    return [];
  }
  try {
    let parsed;
    if (raw.startsWith('[') || raw.startsWith('{')) {
      parsed = JSON.parse(raw);
      if (!Array.isArray(parsed)) {
        el.importValidationMsg.textContent = 'Error: JSON root must be an array [ ... ].';
        return [];
      }
    } else {
      parsed = parseCsvRows(raw);
      if (parsed.length === 0) {
        el.importValidationMsg.textContent =
          'Error: Could not parse CSV. Ensure a header row + at least one data row.';
        return [];
      }
    }

    const skipDuplicates = el.importSkipDuplicates?.checked ?? true;
    const existingPromptKeys = new Set(
      state.questions.map((q) => normalizePromptKey(q.prompt))
    );
    const seenInBatch = new Set();
    let duplicateCount = 0;

    const valid = [];
    const now = Date.now();
    parsed.forEach((item, idx) => {
      const subject = ['profEd', 'genEd', 'specialization'].includes(item.subject_name)
        ? item.subject_name
        : 'profEd';
      const choices = Array.isArray(item.choices)
        ? item.choices.map((c) => String(c).trim())
        : [];
      const correct = Number(item.correct_index);
      if (
        typeof item.prompt === 'string' &&
        item.prompt.trim().length >= 10 &&
        choices.length === 4 &&
        choices.every((c) => c.length > 0) &&
        Number.isInteger(correct) &&
        correct >= 0 &&
        correct <= 3 &&
        typeof item.rationale === 'string' &&
        item.rationale.trim().length >= 5
      ) {
        const promptKey = normalizePromptKey(item.prompt);
        const isDup =
          existingPromptKeys.has(promptKey) || seenInBatch.has(promptKey);
        if (isDup) {
          duplicateCount++;
          if (skipDuplicates) return;
        }
        seenInBatch.add(promptKey);

        const rawPathways = Array.isArray(item.pathway_id)
          ? item.pathway_id.map((p) => String(p).trim()).filter(Boolean)
          : typeof item.pathway_id === 'string' && item.pathway_id.trim()
            ? item.pathway_id.split(/[|,]/).map((p) => p.trim()).filter(Boolean)
            : [];
        valid.push({
          id: item.id || `cms_${subject}_${now}_${idx}`,
          subject_name: subject,
          sub_category: String(item.sub_category || 'General').trim(),
          major_tag:
            subject === 'specialization' && item.major_tag
              ? String(item.major_tag).trim()
              : null,
          topic: String(item.topic || 'General').trim(),
          bloom_level: item.bloom_level || 'apply',
          difficulty: item.difficulty || 'moderate',
          review_status: item.review_status || 'published',
          pathway_id: rawPathways.length > 0 ? rawPathways : null,
          exam_level: item.exam_level ? String(item.exam_level).trim() : null,
          curriculum_version: item.curriculum_version
            ? String(item.curriculum_version).trim()
            : null,
          blueprint_version: item.blueprint_version
            ? String(item.blueprint_version).trim()
            : null,
          prompt: item.prompt.trim(),
          choices,
          correct_index: correct,
          rationale: item.rationale.trim(),
          updated_at: new Date().toISOString(),
        });
      }
    });
    const dupMsg =
      duplicateCount > 0
        ? ` • ${duplicateCount} duplicate${duplicateCount === 1 ? '' : 's'} ${skipDuplicates ? 'skipped' : 'detected'}`
        : '';
    el.importValidationMsg.textContent = `${valid.length} of ${parsed.length} questions ready to import${dupMsg}.`;
    return valid;
  } catch (err) {
    el.importValidationMsg.textContent = `Invalid payload: ${err.message}`;
    return [];
  }
}

async function handleBulkImport() {
  const validRows = validateImportJson();
  if (validRows.length === 0) {
    showToast('No valid questions found in JSON.');
    return;
  }
  el.importSubmitBtn.disabled = true;
  const batchSize = 200;
  try {
    for (let i = 0; i < validRows.length; i += batchSize) {
      const batch = validRows.slice(i, i + batchSize);
      el.importSubmitBtn.textContent = `Importing ${Math.min(i + batch.length, validRows.length)} / ${validRows.length}...`;
      const { error } = await supabase
        .from('lpt_questions')
        .upsert(batch, { onConflict: 'id' });
      if (error) throw error;
    }
    el.importBackdrop.classList.add('hidden');
    el.importJsonText.value = '';
    el.importValidationMsg.textContent = '';
    showToast(`Imported ${validRows.length} questions into CMS!`);
    await refreshAllData();
  } catch (err) {
    showToast(`Import failed: ${err.message || err}`);
  } finally {
    el.importSubmitBtn.disabled = false;
    el.importSubmitBtn.textContent = 'Import Questions';
  }
}

function generateTempPassword(length = 12) {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#%';
  const arr = new Uint32Array(length);
  crypto.getRandomValues(arr);
  return Array.from(arr, (n) => chars[n % chars.length]).join('');
}

function syncCreateUserVisibility() {
  if (!el.cuMajorField) return;
  const isElem = el.cuLevel.value === 'elementary';
  el.cuMajorField.classList.toggle('hidden', isElem);
}

function openCreateUserModal() {
  if (!el.createUserBackdrop) return;
  el.createUserForm.reset();
  el.createUserError.classList.add('hidden');
  el.createUserError.textContent = '';
  el.cuEmailConfirm.checked = true;
  syncCreateUserVisibility();
  el.createUserBackdrop.classList.remove('hidden');
  el.cuName.focus();
}

function closeCreateUserModal() {
  el.createUserBackdrop?.classList.add('hidden');
}

async function handleCreateUserSubmit(event) {
  event.preventDefault();
  el.createUserError.classList.add('hidden');
  el.createUserError.textContent = '';

  const email = el.cuEmail.value.trim();
  const password = el.cuPassword.value;
  const fullName = el.cuName.value.trim();
  const role = el.cuRole.value;
  const lptLevel = el.cuLevel.value;
  const major = el.cuMajor.value;
  const emailConfirm = el.cuEmailConfirm.checked;

  if (password.length < 8) {
    el.createUserError.textContent = 'Password must be at least 8 characters long.';
    el.createUserError.classList.remove('hidden');
    return;
  }

  el.createUserSubmit.disabled = true;
  el.createUserSubmit.textContent = 'Creating...';

  try {
    const { data, error } = await supabase.functions.invoke('admin-create-user', {
      body: {
        email,
        password,
        full_name: fullName,
        role,
        lpt_level: lptLevel,
        major,
        email_confirm: emailConfirm,
      },
    });
    if (error) {
      let msg = error.message || 'Could not create user.';
      if (error.context) {
        try {
          const errJson = await error.context.json();
          if (errJson?.error) msg = errJson.error;
        } catch (_) {}
      }
      throw new Error(msg);
    }
    if (data?.error) throw new Error(data.error);

    closeCreateUserModal();
    showToast(`Created ${role} account for ${email}.`);
    await refreshAllData();
  } catch (err) {
    el.createUserError.textContent = err.message || String(err);
    el.createUserError.classList.remove('hidden');
  } finally {
    el.createUserSubmit.disabled = false;
    el.createUserSubmit.textContent = 'Create Account';
  }
}

el.newUserBtn?.addEventListener('click', openCreateUserModal);
el.createUserClose?.addEventListener('click', closeCreateUserModal);
el.createUserCancel?.addEventListener('click', closeCreateUserModal);
el.createUserBackdrop?.addEventListener('click', (e) => {
  if (e.target === el.createUserBackdrop) closeCreateUserModal();
});
el.cuLevel?.addEventListener('change', syncCreateUserVisibility);
el.cuGenPassword?.addEventListener('click', () => {
  el.cuPassword.value = generateTempPassword(12);
});
el.createUserForm?.addEventListener('submit', handleCreateUserSubmit);

// ==================== User Management Slide-Over Drawer ====================
async function openLearnerDrawer(userId) {
  const learner = state.learners.find((l) => l.user_id === userId);
  if (!learner) return;

  const isSelf =
    learner.email &&
    state.user?.email &&
    learner.email.toLowerCase() === state.user.email.toLowerCase();

  const isAdmin = Boolean(learner.is_admin);
  el.drawerLearnerName.textContent =
    learner.learner_name || (isAdmin ? 'Bloom LPT Admin' : 'Future Teacher');
  el.drawerLearnerMeta.textContent = isAdmin
    ? `Admin • Verified • ${learner.email || learner.user_id} • Joined ${formatDate(learner.created_at)}`
    : `${learner.email || learner.user_id} • Joined ${formatDate(learner.created_at)}`;
  el.drawerBackdrop.classList.remove('hidden');

  const majorOptions = SECONDARY_MAJORS.map(
    (m) =>
      `<option value="${escapeHtml(m)}" ${learner.major === m ? 'selected' : ''}>${escapeHtml(m)}</option>`
  ).join('');

  el.drawerBody.innerHTML = `
    <div class="drawer-section">
      <h4>${isAdmin ? 'Admin Account &amp; Access' : 'Manage Account &amp; Profile'}</h4>
      ${
        !state.usersRpcAvailable
          ? '<div class="alert alert-info">Run <code>20261206_admin_user_management.sql</code> to enable editing &amp; role management.</div>'
          : isAdmin
            ? `
        <div class="actions-cell" style="margin-bottom:12px;">
          <span class="badge badge-info">Admin</span>
          <span class="badge badge-success">Verified</span>
          <span class="badge badge-neutral">Full Portal &amp; CMS Access</span>
        </div>
        <form id="drawer-edit-user-form">
          <div class="field">
            <label for="edit-u-name">Admin Display Name</label>
            <input id="edit-u-name" type="text" maxlength="36" value="${escapeHtml(learner.learner_name || 'Bloom LPT Admin')}" required />
          </div>
          <div class="actions-cell">
            <button id="drawer-save-user-btn" type="submit" class="btn btn-primary btn-sm">Save Name</button>
            ${
              learner.email && !isSelf
                ? '<button id="drawer-role-btn" type="button" class="btn btn-sm btn-danger">Revoke Admin</button>'
                : ''
            }
          </div>
        </form>
      `
            : `
        <form id="drawer-edit-user-form">
          <div class="field">
            <label for="edit-u-name">Learner Name</label>
            <input id="edit-u-name" type="text" maxlength="36" value="${escapeHtml(learner.learner_name || '')}" required />
          </div>
          <div class="form-grid-2">
            <div class="field">
              <label for="edit-u-level">PRC Track</label>
              <select id="edit-u-level">
                <option value="elementary" ${learner.lpt_level === 'elementary' ? 'selected' : ''}>Elementary (BEEd)</option>
                <option value="secondary" ${learner.lpt_level !== 'elementary' ? 'selected' : ''}>Secondary (BSEd)</option>
              </select>
            </div>
            <div class="field">
              <label for="edit-u-major">Major</label>
              <select id="edit-u-major">
                <option value="Generalist" ${learner.major === 'Generalist' ? 'selected' : ''}>Generalist</option>
                ${majorOptions}
              </select>
            </div>
          </div>
          <div class="form-grid-2">
            <div class="field">
              <label for="edit-u-goal">Daily Goal</label>
              <input id="edit-u-goal" type="text" value="${escapeHtml(learner.daily_question_goal ?? 15)}" />
            </div>
            <div class="field">
              <label for="edit-u-onboarding">Onboarding Status</label>
              <select id="edit-u-onboarding">
                <option value="true" ${learner.survey_completed ? 'selected' : ''}>Completed</option>
                <option value="false" ${!learner.survey_completed ? 'selected' : ''}>Reset (Show Again)</option>
              </select>
            </div>
          </div>
          <div class="actions-cell">
            <button id="drawer-save-user-btn" type="submit" class="btn btn-primary btn-sm">Save Changes</button>
            ${
              learner.email && !isSelf
                ? `<button id="drawer-role-btn" type="button" class="btn btn-sm ${learner.is_admin ? 'btn-danger' : ''}">${learner.is_admin ? 'Revoke Admin' : 'Grant Admin'}</button>`
                : ''
            }
          </div>
        </form>
      `
      }
    </div>

    <div class="drawer-section">
      <h4>Account Moderation (Suspend, Ban, Delete)</h4>
      ${
        !state.usersRpcAvailable
          ? '<div class="alert alert-info">Run <code>20261206_admin_user_management.sql</code> to enable moderation actions.</div>'
          : isSelf
            ? '<div class="cell-sub">Self-moderation is disabled for your active admin account.</div>'
            : (() => {
                const rest = getRestrictionStatus(learner);
                const statusBanner =
                  rest.kind === 'banned'
                    ? `<div class="alert alert-error"><strong>Permanently Banned</strong>${learner.ban_reason ? ` — ${escapeHtml(learner.ban_reason)}` : ''}<div style="margin-top:8px;"><button id="drawer-unban-btn" type="button" class="btn btn-sm">Lift Permanent Ban</button></div></div>`
                    : rest.kind === 'suspended'
                      ? `<div class="alert alert-error"><strong>Suspended until ${escapeHtml(formatDateTime(learner.banned_until))}</strong>${learner.ban_reason ? `<br/>Reason: ${escapeHtml(learner.ban_reason)}` : ''}<div style="margin-top:8px;"><button id="drawer-unban-btn" type="button" class="btn btn-sm">Unsuspend Now</button></div></div>`
                      : '';
                return `
                  ${statusBanner}
                  <div class="field">
                    <label>Quick Suspension Presets</label>
                    <div class="preset-row">
                      <button type="button" class="preset-btn" data-suspend-preset="0,1">1 Hour</button>
                      <button type="button" class="preset-btn" data-suspend-preset="0,12">12 Hours</button>
                      <button type="button" class="preset-btn" data-suspend-preset="1,0">24 Hours</button>
                      <button type="button" class="preset-btn active" data-suspend-preset="3,0">3 Days</button>
                      <button type="button" class="preset-btn" data-suspend-preset="7,0">7 Days</button>
                      <button type="button" class="preset-btn" data-suspend-preset="30,0">30 Days</button>
                    </div>
                  </div>
                  <div class="form-grid-2">
                    <div class="field">
                      <label for="mod-days">Custom Days</label>
                      <input id="mod-days" type="number" min="0" max="3650" value="3" />
                    </div>
                    <div class="field">
                      <label for="mod-hours">Custom Hours</label>
                      <input id="mod-hours" type="number" min="0" max="23" value="0" />
                    </div>
                  </div>
                  <div class="field">
                    <label for="mod-exact-until">Or Exact End Date &amp; Time (optional)</label>
                    <input id="mod-exact-until" type="datetime-local" />
                  </div>
                  <div class="field">
                    <label for="mod-reason">Reason (optional)</label>
                    <input id="mod-reason" type="text" maxlength="160" placeholder="e.g., Repeated spam in Bloom Community" value="${escapeHtml(learner.ban_reason || '')}" />
                  </div>
                  <div class="actions-cell" style="margin-bottom:12px;">
                    <button id="drawer-suspend-btn" type="button" class="btn btn-primary btn-sm">Suspend Temporarily</button>
                    <button id="drawer-ban-btn" type="button" class="btn btn-danger btn-sm">Permanent Ban</button>
                  </div>
                  <div class="danger-box">
                    <div style="font-size:12px;color:var(--danger);font-weight:600;">Danger Zone — Irreversible</div>
                    <div class="cell-sub" style="margin:0;">Deletes this user from Supabase Auth and permanently wipes all synced progress, sessions, and community posts.</div>
                    <div>
                      <button id="drawer-delete-user-btn" type="button" class="btn btn-danger btn-sm">Delete Account Permanently</button>
                    </div>
                  </div>
                `;
              })()
      }
    </div>

    ${
      isAdmin
        ? ''
        : `
    <div class="drawer-section">
      <h4>Recent Quiz Sessions</h4>
      <div id="drawer-sessions-container" class="empty-state">Loading recent quiz sessions...</div>
    </div>`
    }
  `;

  // Bind Edit User Save
  const editForm = document.getElementById('drawer-edit-user-form');
  if (editForm) {
    editForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const saveBtn = document.getElementById('drawer-save-user-btn');
      saveBtn.disabled = true;
      saveBtn.textContent = 'Saving...';
      try {
        const levelEl = document.getElementById('edit-u-level');
        const majorEl = document.getElementById('edit-u-major');
        const goalEl = document.getElementById('edit-u-goal');
        const onboardingEl = document.getElementById('edit-u-onboarding');
        const { error } = await supabase.rpc('admin_update_learner', {
          target_user_id: learner.user_id,
          new_learner_name: document.getElementById('edit-u-name').value.trim(),
          new_lpt_level: levelEl ? levelEl.value : (learner.lpt_level || 'secondary'),
          new_major: majorEl ? majorEl.value : (learner.major || 'Generalist'),
          new_daily_goal: goalEl ? Number(goalEl.value) || 15 : (learner.daily_question_goal ?? 15),
          new_survey_completed: onboardingEl
            ? onboardingEl.value === 'true'
            : Boolean(learner.survey_completed ?? true),
        });
        if (error) throw error;
        showToast('User profile updated.');
        await refreshAllData();
        el.drawerBackdrop.classList.add('hidden');
      } catch (err) {
        showToast(`Update failed: ${err.message || err}`);
      } finally {
        saveBtn.disabled = false;
        saveBtn.textContent = 'Save Changes';
      }
    });
  }

  // Bind Grant / Revoke Admin
  const roleBtn = document.getElementById('drawer-role-btn');
  if (roleBtn && learner.email) {
    roleBtn.addEventListener('click', async () => {
      const nextAdmin = !learner.is_admin;
      if (
        !confirm(
          nextAdmin
            ? `Grant full Admin Portal access to ${learner.email}?`
            : `Revoke Admin Portal access from ${learner.email}?`
        )
      ) {
        return;
      }
      const { error } = await supabase.rpc('admin_set_role', {
        target_email: learner.email,
        make_admin: nextAdmin,
      });
      if (error) {
        showToast(`Role update failed: ${error.message}`);
      } else {
        showToast(nextAdmin ? 'Admin access granted.' : 'Admin access revoked.');
        await refreshAllData();
        el.drawerBackdrop.classList.add('hidden');
      }
    });
  }

  // Bind Suspension Presets
  el.drawerBody.querySelectorAll('[data-suspend-preset]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const [d, h] = btn.dataset.suspendPreset.split(',');
      const daysInput = document.getElementById('mod-days');
      const hoursInput = document.getElementById('mod-hours');
      const exactInput = document.getElementById('mod-exact-until');
      if (daysInput) daysInput.value = d;
      if (hoursInput) hoursInput.value = h;
      if (exactInput) exactInput.value = '';
      el.drawerBody
        .querySelectorAll('[data-suspend-preset]')
        .forEach((b) => b.classList.toggle('active', b === btn));
    });
  });

  // Bind Temporary Suspend
  const suspendBtn = document.getElementById('drawer-suspend-btn');
  if (suspendBtn) {
    suspendBtn.addEventListener('click', async () => {
      const exactVal = document.getElementById('mod-exact-until')?.value;
      const days = Math.max(0, Number(document.getElementById('mod-days')?.value) || 0);
      const hours = Math.max(0, Number(document.getElementById('mod-hours')?.value) || 0);
      const reason = document.getElementById('mod-reason')?.value.trim() || null;

      let untilDate;
      if (exactVal) {
        untilDate = new Date(exactVal);
      } else {
        const totalMs = (days * 24 + hours) * 3600 * 1000;
        if (totalMs <= 0) {
          showToast('Please select a preset, custom duration, or future date/time.');
          return;
        }
        untilDate = new Date(Date.now() + totalMs);
      }

      if (Number.isNaN(untilDate.getTime()) || untilDate.getTime() <= Date.now()) {
        showToast('Suspension end time must be in the future.');
        return;
      }

      if (
        !confirm(
          `Suspend ${learner.email || learner.learner_name} until ${formatDateTime(untilDate.toISOString())}?`
        )
      ) {
        return;
      }

      suspendBtn.disabled = true;
      const { error } = await supabase.rpc('admin_suspend_user', {
        target_user_id: learner.user_id,
        suspend_until: untilDate.toISOString(),
        reason,
      });
      suspendBtn.disabled = false;
      if (error) {
        showToast(`Suspend failed: ${error.message}`);
      } else {
        showToast('User suspended & active sessions revoked.');
        await refreshAllData();
        el.drawerBackdrop.classList.add('hidden');
      }
    });
  }

  // Bind Permanent Ban
  const banBtn = document.getElementById('drawer-ban-btn');
  if (banBtn) {
    banBtn.addEventListener('click', async () => {
      const reason = document.getElementById('mod-reason')?.value.trim() || null;
      if (
        !confirm(
          `Permanently BAN ${learner.email || learner.learner_name}? They will be logged out and blocked from signing in.`
        )
      ) {
        return;
      }
      banBtn.disabled = true;
      const { error } = await supabase.rpc('admin_suspend_user', {
        target_user_id: learner.user_id,
        suspend_until: '9999-12-31T23:59:59.000Z',
        reason,
      });
      banBtn.disabled = false;
      if (error) {
        showToast(`Ban failed: ${error.message}`);
      } else {
        showToast('User permanently banned.');
        await refreshAllData();
        el.drawerBackdrop.classList.add('hidden');
      }
    });
  }

  // Bind Unban / Unsuspend
  const unbanBtn = document.getElementById('drawer-unban-btn');
  if (unbanBtn) {
    unbanBtn.addEventListener('click', async () => {
      unbanBtn.disabled = true;
      const { error } = await supabase.rpc('admin_unban_user', {
        target_user_id: learner.user_id,
      });
      unbanBtn.disabled = false;
      if (error) {
        showToast(`Unban failed: ${error.message}`);
      } else {
        showToast('Account access restored.');
        await refreshAllData();
        el.drawerBackdrop.classList.add('hidden');
      }
    });
  }

  // Bind Permanent Delete Account
  const delUserBtn = document.getElementById('drawer-delete-user-btn');
  if (delUserBtn) {
    delUserBtn.addEventListener('click', async () => {
      const typed = prompt(
        `Type DELETE to permanently delete ${learner.email || learner.learner_name} and wipe all their data:`
      );
      if (typed !== 'DELETE') {
        if (typed !== null) showToast('Deletion cancelled (did not type DELETE).');
        return;
      }
      delUserBtn.disabled = true;
      const { error } = await supabase.rpc('admin_delete_user', {
        target_user_id: learner.user_id,
      });
      delUserBtn.disabled = false;
      if (error) {
        showToast(`Delete failed: ${error.message}`);
      } else {
        showToast('User account permanently deleted.');
        await refreshAllData();
        el.drawerBackdrop.classList.add('hidden');
      }
    });
  }

  // Load recent quiz sessions
  const sessionsEl = document.getElementById('drawer-sessions-container');
  const { data, error } = await supabase
    .from('user_quiz_sessions')
    .select(
      'title,subject_name,score_percent,correct_count,total_items,is_timed_exam,completed_at'
    )
    .eq('user_id', userId)
    .order('completed_at', { ascending: false })
    .limit(20);

  if (error) {
    sessionsEl.innerHTML = `<div class="alert alert-error">${escapeHtml(error.message)}</div>`;
    return;
  }

  if (!data || data.length === 0) {
    sessionsEl.innerHTML = 'No synced quiz sessions yet.';
    return;
  }

  sessionsEl.classList.remove('empty-state');
  sessionsEl.innerHTML = `
    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Session</th>
            <th>Score</th>
            <th>Date</th>
          </tr>
        </thead>
        <tbody>
          ${data
            .map(
              (s) => `
            <tr>
              <td>
                <div class="cell-title">${escapeHtml(s.title)}</div>
                <div class="cell-sub">${escapeHtml(s.subject_name || 'Mixed')}${s.is_timed_exam ? ' • Timed' : ''}</div>
              </td>
              <td class="mono">${s.score_percent}% (${s.correct_count}/${s.total_items})</td>
              <td>${formatRelative(s.completed_at)}</td>
            </tr>`
            )
            .join('')}
        </tbody>
      </table>
    </div>
  `;
}

// ==================== Navigation ====================
const SECTION_TITLES = {
  overview: 'Overview',
  learners: 'Users & Learners',
  questions: 'Question Bank CMS',
  reports: 'Question Reports',
  community: 'Community Moderation',
};

function switchSection(section) {
  state.section = section;
  el.sectionTitle.textContent = SECTION_TITLES[section] || 'Admin';
  el.topbarNewQuestionBtn.classList.toggle('hidden', section !== 'questions');
  el.topbarImportBtn.classList.toggle('hidden', section !== 'questions');

  document.querySelectorAll('.nav-btn').forEach((btn) => {
    btn.classList.toggle('active', btn.dataset.section === section);
  });
  document.querySelectorAll('.admin-section').forEach((sec) => {
    sec.classList.toggle('hidden', sec.id !== `section-${section}`);
  });
  el.sidebar.classList.remove('open');
}

// ==================== Event Listeners ====================
el.loginForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  clearAuthError();
  setKeepLoggedInEnabled(Boolean(el.loginRemember?.checked ?? true));
  el.loginSubmit.disabled = true;
  el.loginSubmit.textContent = 'Signing in...';

  try {
    const { data, error } = await supabase.auth.signInWithPassword({
      email: el.loginEmail.value.trim(),
      password: el.loginPassword.value,
    });
    if (error) throw error;

    const isAdmin = await verifyAdminAccess(data.user);
    if (!isAdmin) {
      await supabase.auth.signOut();
      return;
    }
    await enterAdminPortal(data.user);
  } catch (err) {
    showAuthError(escapeHtml(err.message || 'Sign-in failed.'));
  } finally {
    el.loginSubmit.disabled = false;
    el.loginSubmit.textContent = 'Sign In';
  }
});

el.logoutBtn.addEventListener('click', async () => {
  await supabase.auth.signOut();
  exitToAuth();
  showToast('Signed out.');
});

el.mobileMenuBtn.addEventListener('click', () => el.sidebar.classList.toggle('open'));
el.refreshBtn.addEventListener('click', () => refreshAllData());
el.topbarNewQuestionBtn.addEventListener('click', () => openQuestionModal());
el.topbarImportBtn.addEventListener('click', () =>
  el.importBackdrop.classList.remove('hidden')
);

el.qModalClose.addEventListener('click', closeQuestionModal);
el.qModalCancel.addEventListener('click', closeQuestionModal);
el.qForm.addEventListener('submit', handleQuestionSave);

el.importClose.addEventListener('click', () =>
  el.importBackdrop.classList.add('hidden')
);
el.importCancel.addEventListener('click', () =>
  el.importBackdrop.classList.add('hidden')
);
el.importJsonText.addEventListener('input', validateImportJson);
el.importFileInput.addEventListener('change', async (e) => {
  const file = e.target.files?.[0];
  if (!file) return;
  el.importJsonText.value = await file.text();
  validateImportJson();
});
el.downloadSampleCsvBtn?.addEventListener('click', () => {
  const csv = [
    'subject_name,sub_category,major_tag,topic,bloom_level,difficulty,review_status,exam_level,curriculum_version,pathway_id,blueprint_version,prompt,choice_a,choice_b,choice_c,choice_d,correct_index,rationale',
    '"profEd","Assessment of Learning","","Formative Assessment","apply","moderate","published","Shared","current","beed|bsed","","Which classroom assessment strategy best helps learners monitor their own understanding during a lesson?","Quarterly summative exam","Exit ticket with self-reflection prompt","Standardized achievement test","Final semester grading rubric",1,"Exit tickets with self-reflection exemplify Assessment AS and FOR Learning, giving immediate feedback during instruction."',
  ].join('\n');
  triggerDownload('bloom-lpt-sample-questions.csv', csv, 'text/csv');
});

el.importSkipDuplicates?.addEventListener('change', validateImportJson);
el.qSubject.addEventListener('change', syncQuestionFormVisibility);
el.qSaveNextBtn?.addEventListener('click', () => saveQuestion({ addNext: true }));
el.qPathwayChips?.addEventListener('click', (e) => {
  const chip = e.target.closest('[data-pathway-chip]');
  if (!chip) return;
  chip.classList.toggle('active');
  syncPathwayChipsToHiddenInput();
});

el.downloadSampleBtn.addEventListener('click', () => {
  const sample = [
    {
      subject_name: 'profEd',
      sub_category: 'Assessment of Learning',
      topic: 'Formative Assessment',
      bloom_level: 'apply',
      difficulty: 'moderate',
      review_status: 'published',
      exam_level: 'Shared',
      pathway_id: ['beed_current', 'bsed_english'],
      curriculum_version: 'current',
      blueprint_version: null,
      prompt:
        'Which classroom assessment strategy best helps learners monitor their own understanding during a lesson?',
      choices: [
        'Quarterly summative exam',
        'Exit ticket with self-reflection prompt',
        'Standardized achievement test',
        'Final semester grading rubric',
      ],
      correct_index: 1,
      rationale:
        'Exit tickets with self-reflection exemplify Assessment AS and FOR Learning, giving immediate feedback during instruction.',
    },
  ];
  triggerDownload(
    'bloom-lpt-sample-questions.json',
    JSON.stringify(sample, null, 2),
    'application/json'
  );
});
el.importSubmitBtn.addEventListener('click', handleBulkImport);

el.qPreviewClose.addEventListener('click', () =>
  el.qPreviewBackdrop.classList.add('hidden')
);
el.qPreviewBackdrop.addEventListener('click', (e) => {
  if (e.target === el.qPreviewBackdrop)
    el.qPreviewBackdrop.classList.add('hidden');
});

el.drawerCloseBtn.addEventListener('click', () =>
  el.drawerBackdrop.classList.add('hidden')
);
el.drawerBackdrop.addEventListener('click', (e) => {
  if (e.target === el.drawerBackdrop) el.drawerBackdrop.classList.add('hidden');
});

document.querySelectorAll('.nav-btn').forEach((btn) => {
  btn.addEventListener('click', () => switchSection(btn.dataset.section));
});
document.querySelectorAll('[data-jump]').forEach((btn) => {
  btn.addEventListener('click', () => switchSection(btn.dataset.jump));
});

// Live search & filter bindings
el.learnerSearch.addEventListener('input', renderLearners);
el.learnerTrackFilter.addEventListener('change', renderLearners);
el.learnerRoleFilter.addEventListener('change', renderLearners);
el.questionSearch.addEventListener('input', () => {
  state.questionPage = 1;
  renderQuestions();
});
el.questionSubjectFilter.addEventListener('change', () => {
  state.questionPage = 1;
  renderCmsCoverage();
  renderQuestions();
});
el.questionMajorFilter.addEventListener('change', () => {
  state.questionPage = 1;
  renderQuestions();
});
el.questionStatusFilter.addEventListener('change', () => {
  state.questionPage = 1;
  renderQuestions();
});
el.questionValidationFilter?.addEventListener('change', () => {
  state.questionPage = 1;
  renderQuestions();
});
el.cmsPageSize?.addEventListener('change', () => {
  state.questionPageSize = Number(el.cmsPageSize.value) || 25;
  state.questionPage = 1;
  renderQuestions();
});
el.cmsPagePrev?.addEventListener('click', () => {
  if (state.questionPage > 1) {
    state.questionPage--;
    renderQuestions();
  }
});
el.cmsPageNext?.addEventListener('click', () => {
  state.questionPage++;
  renderQuestions();
});
el.reportStatusFilter.addEventListener('change', renderQuestionReports);
el.communitySearch.addEventListener('input', renderCommunity);
el.communityTopicFilter.addEventListener('change', renderCommunity);

// Export CSV / JSON
el.exportUsersBtn.addEventListener('click', () => {
  const rows = getFilteredLearners();
  const header = 'Name,Email,Role,Track,Major,Streak,Drills,Onboarding,LastActive';
  const csv = [
    header,
    ...rows.map((l) =>
      [
        l.learner_name || '',
        l.email || '',
        l.is_admin ? 'admin' : 'learner',
        l.lpt_level || '',
        l.major || '',
        l.streak_days ?? 0,
        l.drills_completed ?? 0,
        l.survey_completed ? 'completed' : 'pending',
        l.last_sign_in_at || l.updated_at || '',
      ]
        .map((v) => {
          const raw = String(v);
          const safe = /^[=+\-@\t\r]/.test(raw) ? `'${raw}` : raw;
          return `"${safe.replaceAll('"', '""')}"`;
        })
        .join(',')
    ),
  ].join('\n');
  triggerDownload('bloom-lpt-users.csv', csv, 'text/csv');
});

el.exportQuestionsBtn.addEventListener('click', () => {
  const rows = getFilteredQuestions();
  triggerDownload(
    'bloom-lpt-cms-questions.json',
    JSON.stringify(rows, null, 2),
    'application/json'
  );
});

// Bulk CMS checkboxes & actions
el.qSelectAll.addEventListener('change', () => {
  const filtered = getFilteredQuestions();
  if (el.qSelectAll.checked) {
    filtered.forEach((q) => state.selectedQuestionIds.add(q.id));
  } else {
    filtered.forEach((q) => state.selectedQuestionIds.delete(q.id));
  }
  renderQuestions();
});

async function runBulkStatusUpdate(newStatus) {
  const ids = Array.from(state.selectedQuestionIds);
  if (ids.length === 0) return;
  const chunkSize = 200;
  try {
    for (let i = 0; i < ids.length; i += chunkSize) {
      const chunk = ids.slice(i, i + chunkSize);
      const { error } = await supabase
        .from('lpt_questions')
        .update({ review_status: newStatus, updated_at: new Date().toISOString() })
        .in('id', chunk);
      if (error) throw error;
    }
    state.selectedQuestionIds.clear();
    showToast(`${ids.length} questions marked ${newStatus}.`);
    await refreshAllData();
  } catch (err) {
    showToast(`Bulk update failed: ${err.message || err}`);
  }
}

el.bulkPublishBtn.addEventListener('click', () => runBulkStatusUpdate('published'));
el.bulkArchiveBtn.addEventListener('click', () => runBulkStatusUpdate('archived'));
el.bulkClearBtn.addEventListener('click', () => {
  state.selectedQuestionIds.clear();
  renderQuestions();
});
el.bulkDeleteBtn.addEventListener('click', async () => {
  const ids = Array.from(state.selectedQuestionIds);
  if (ids.length === 0) return;
  if (!confirm(`Permanently delete ${ids.length} selected questions?`)) return;
  const chunkSize = 200;
  try {
    for (let i = 0; i < ids.length; i += chunkSize) {
      const chunk = ids.slice(i, i + chunkSize);
      const { error } = await supabase.from('lpt_questions').delete().in('id', chunk);
      if (error) throw error;
    }
    state.selectedQuestionIds.clear();
    showToast(`Deleted ${ids.length} questions.`);
    await refreshAllData();
  } catch (err) {
    showToast(`Bulk delete failed: ${err.message || err}`);
  }
});

// Delegated table & coverage actions
document.addEventListener('change', async (e) => {
  const cb = e.target.closest('[data-select-q]');
  if (cb) {
    const id = cb.dataset.selectQ;
    if (cb.checked) state.selectedQuestionIds.add(id);
    else state.selectedQuestionIds.delete(id);
    updateBulkBar();
    return;
  }

  const statusSel = e.target.closest('[data-inline-status-q]');
  if (statusSel) {
    const id = statusSel.dataset.inlineStatusQ;
    const nextStatus = statusSel.value;
    statusSel.disabled = true;
    const { error } = await supabase
      .from('lpt_questions')
      .update({ review_status: nextStatus, updated_at: new Date().toISOString() })
      .eq('id', id);
    statusSel.disabled = false;
    if (error) {
      showToast(`Status update failed: ${error.message}`);
      await refreshAllData();
    } else {
      const target = state.questions.find((q) => q.id === id);
      if (target) target.review_status = nextStatus;
      showToast(`Marked ${nextStatus.replace('_', ' ')}.`);
      renderOverview();
    }
  }
});

document.addEventListener('click', async (e) => {
  const cmsCard = e.target.closest('[data-cms-filter]');
  if (cmsCard) {
    el.questionSubjectFilter.value = cmsCard.dataset.cmsFilter;
    renderCmsCoverage();
    renderQuestions();
    return;
  }

  const previewQ = e.target.closest('[data-preview-q]');
  if (previewQ) {
    openQuestionPreview(previewQ.dataset.previewQ);
    return;
  }

  const learnerRow = e.target.closest('[data-learner-id]');
  if (learnerRow) {
    openLearnerDrawer(learnerRow.dataset.learnerId);
    return;
  }

  const editQ = e.target.closest('[data-edit-q]');
  if (editQ) {
    const q = state.questions.find((item) => item.id === editQ.dataset.editQ);
    if (q) openQuestionModal(q, false);
    return;
  }

  const dupQ = e.target.closest('[data-dup-q]');
  if (dupQ) {
    const q = state.questions.find((item) => item.id === dupQ.dataset.dupQ);
    if (q) openQuestionModal(q, true);
    return;
  }

  const toggleQ = e.target.closest('[data-toggle-q]');
  if (toggleQ) {
    const id = toggleQ.dataset.toggleQ;
    const nextStatus = toggleQ.dataset.nextStatus;
    const { error } = await supabase
      .from('lpt_questions')
      .update({ review_status: nextStatus, updated_at: new Date().toISOString() })
      .eq('id', id);
    if (error) {
      showToast(`Error: ${error.message}`);
    } else {
      showToast(`Question marked ${nextStatus}.`);
      await refreshAllData();
    }
    return;
  }

  const deleteQ = e.target.closest('[data-delete-q]');
  if (deleteQ) {
    const id = deleteQ.dataset.deleteQ;
    if (!confirm(`Permanently delete question "${id}"?`)) return;
    const { error } = await supabase.from('lpt_questions').delete().eq('id', id);
    if (error) {
      showToast(`Error: ${error.message}`);
    } else {
      showToast('Question deleted.');
      await refreshAllData();
    }
    return;
  }

  const repStatus = e.target.closest('[data-report-status]');
  if (repStatus) {
    const { error } = await supabase
      .from('question_reports')
      .update({ status: repStatus.dataset.status })
      .eq('id', repStatus.dataset.reportStatus);
    if (error) {
      showToast(`Error: ${error.message}`);
    } else {
      showToast(`Report marked ${repStatus.dataset.status}.`);
      await refreshAllData();
    }
    return;
  }

  const delRep = e.target.closest('[data-delete-report]');
  if (delRep) {
    if (!confirm('Delete this question report?')) return;
    const { error } = await supabase
      .from('question_reports')
      .delete()
      .eq('id', delRep.dataset.deleteReport);
    if (error) {
      showToast(`Error: ${error.message}`);
    } else {
      showToast('Report deleted.');
      await refreshAllData();
    }
    return;
  }

  const delPost = e.target.closest('[data-delete-post]');
  if (delPost) {
    if (!confirm('Permanently delete this community post and its replies?')) return;
    const { error } = await supabase
      .from('community_posts')
      .delete()
      .eq('id', delPost.dataset.deletePost);
    if (error) {
      showToast(`Error: ${error.message}`);
    } else {
      showToast('Community post deleted.');
      await refreshAllData();
    }
    return;
  }

  const dismissComm = e.target.closest('[data-dismiss-comm-report]');
  if (dismissComm) {
    const { error } = await supabase
      .from('community_reports')
      .delete()
      .eq('id', dismissComm.dataset.dismissCommReport);
    if (error) {
      showToast(`Error: ${error.message}`);
    } else {
      showToast('Community report dismissed.');
      await refreshAllData();
    }
  }
});

// ==================== Bootstrap Session ====================
if (el.loginRemember) {
  el.loginRemember.checked = isKeepLoggedInEnabled();
  el.loginRemember.addEventListener('change', () => {
    setKeepLoggedInEnabled(el.loginRemember.checked);
  });
}

(async function init() {
  const { data } = await supabase.auth.getSession();
  const user = data?.session?.user;
  if (user) {
    try {
      const isAdmin = await verifyAdminAccess(user);
      if (isAdmin) {
        await enterAdminPortal(user);
        return;
      }
      await supabase.auth.signOut();
    } catch (err) {
      showAuthError(escapeHtml(err.message || 'Unable to verify session.'));
    }
  }
  exitToAuth();
})();
