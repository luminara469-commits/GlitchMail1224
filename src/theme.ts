import {
  Activity,
  Award,
  Ban,
  BarChart3,
  Bell,
  BookOpen,
  Calculator,
  Calendar,
  CheckCircle2,
  ClipboardList,
  Clock,
  Crown,
  Dices,
  Download,
  Eye,
  FileSpreadsheet,
  FolderOpen,
  Gauge,
  Gift,
  HardDrive,
  HelpCircle,
  History,
  Info,
  Key,
  Laptop,
  Layers,
  Lock,
  Mail,
  Megaphone,
  MessageSquare,
  PenSquare,
  PieChart,
  Plus,
  RefreshCw,
  Scale,
  Send,
  Server,
  Shield,
  ShieldCheck,
  SlidersHorizontal,
  Smartphone,
  Sparkles,
  StickyNote,
  Tag,
  Target,
  Trash2,
  TrendingUp,
  Trophy,
  Unlock,
  User,
  Users,
  Wallet,
  Wrench,
  XCircle,
  AlertTriangle,
  Power,
  ArrowUp,
  LucideIcon,
} from 'lucide-react';
import { TileToneName } from './types';

export const TILE_STYLES: Record<TileToneName, { bg: string; fg: string }> = {
  blue: {
    bg: 'bg-[#E6F0FF] dark:bg-[#16284A]',
    fg: 'text-[#2563EB] dark:text-[#6CA2FF]',
  },
  sky: {
    bg: 'bg-[#E1F2FC] dark:bg-[#10303F]',
    fg: 'text-[#0A7BB8] dark:text-[#55BDF0]',
  },
  amber: {
    bg: 'bg-[#FFF3E0] dark:bg-[#3A2A0E]',
    fg: 'text-[#E08A00] dark:text-[#FFB84D]',
  },
  violet: {
    bg: 'bg-[#F3E8FF] dark:bg-[#2B1C47]',
    fg: 'text-[#9333EA] dark:text-[#C084FC]',
  },
  rose: {
    bg: 'bg-[#FFE6EA] dark:bg-[#3F1620]',
    fg: 'text-[#DC2644] dark:text-[#FF6B85]',
  },
  indigo: {
    bg: 'bg-[#E9EBFF] dark:bg-[#1E2149]',
    fg: 'text-[#4F46E5] dark:text-[#8B85FF]',
  },
  green: {
    bg: 'bg-[#E0F7EC] dark:bg-[#0F3327]',
    fg: 'text-[#059669] dark:text-[#34D399]',
  },
  teal: {
    bg: 'bg-[#DCF6F3] dark:bg-[#0E3330]',
    fg: 'text-[#0D9488] dark:text-[#2DD4BF]',
  },
  slate: {
    bg: 'bg-[#EEF1F6] dark:bg-[#1E293B]',
    fg: 'text-[#64748B] dark:text-[#94A3B8]',
  },
};

export function panelTone(t: string): TileToneName {
  switch (t) {
    case 'ok':
    case 'green':
      return 'green';
    case 'bad':
    case 'rose':
    case 'danger':
      return 'rose';
    case 'warn':
    case 'amber':
    case 'gold':
      return 'amber';
    case 'teal':
      return 'teal';
    case 'sky':
      return 'sky';
    case 'violet':
      return 'violet';
    case 'indigo':
      return 'indigo';
    case 'slate':
    case 'off':
      return 'slate';
    default:
      return 'blue';
  }
}

export function statusInfo(s: string): { label: string; tone: TileToneName } {
  switch (s) {
    case 'pending':
      return { label: 'Menunggu ACC', tone: 'amber' };
    case 'approved':
      return { label: 'Disetujui', tone: 'green' };
    case 'rejected':
      return { label: 'Ditolak', tone: 'rose' };
    case 'processing':
      return { label: 'Diproses', tone: 'sky' };
    case 'paid':
      return { label: 'Dibayar', tone: 'green' };
    default:
      return { label: s, tone: 'slate' };
  }
}

export function rp(n: number): string {
  const num = Number.isFinite(n) ? Math.round(n) : 0;
  return 'Rp ' + new Intl.NumberFormat('id-ID').format(num);
}

export function faIcon(name: string): LucideIcon {
  switch (name) {
    case 'clipboard-check':
      return ShieldCheck;
    case 'hand-holding-dollar':
    case 'money-bill-transfer':
      return Wallet;
    case 'comments':
    case 'comments-dollar':
    case 'forum':
      return MessageSquare;
    case 'shield-halved':
      return Shield;
    case 'tags':
    case 'tag':
      return Tag;
    case 'ban':
      return Ban;
    case 'gauge-high':
      return Gauge;
    case 'paper-plane':
      return Send;
    case 'scale-balanced':
      return Scale;
    case 'chart-line':
      return TrendingUp;
    case 'user-shield':
      return ShieldCheck;
    case 'magnifying-glass-chart':
      return BarChart3;
    case 'hard-drive':
    case 'database':
      return HardDrive;
    case 'server':
      return Server;
    case 'trophy':
      return Trophy;
    case 'circle-question':
      return HelpCircle;
    case 'gear':
    case 'screwdriver-wrench':
    case 'wrench':
      return Wrench;
    case 'circle-check':
    case 'check':
      return CheckCircle2;
    case 'power-off':
    case 'right-from-bracket':
      return Power;
    case 'layer-group':
      return Layers;
    case 'sliders':
    case 'sliders-h':
      return SlidersHorizontal;
    case 'clock':
    case 'calendar-day':
    case 'clock-rotate-left':
      return Clock;
    case 'envelope':
      return Mail;
    case 'users':
      return Users;
    case 'user':
    case 'right-to-bracket':
      return User;
    case 'download':
      return Download;
    case 'eye':
      return Eye;
    case 'bullhorn':
      return Megaphone;
    case 'pen-to-square':
      return PenSquare;
    case 'note-sticky':
      return StickyNote;
    case 'dice':
      return Dices;
    case 'laptop':
      return Laptop;
    case 'mobile-screen':
      return Smartphone;
    case 'key':
      return Key;
    case 'lock':
      return Lock;
    case 'unlock':
      return Unlock;
    case 'rotate':
    case 'rotate-left':
      return RefreshCw;
    case 'trash':
      return Trash2;
    case 'triangle-exclamation':
      return AlertTriangle;
    case 'bell':
      return Bell;
    case 'wallet':
      return Wallet;
    case 'gift':
      return Gift;
    case 'folder':
    case 'folder-open':
      return FolderOpen;
    case 'file':
    case 'file-csv':
    case 'file-excel':
      return FileSpreadsheet;
    case 'list-check':
      return ClipboardList;
    case 'chart-pie':
      return PieChart;
    case 'broom':
    case 'compress':
      return Activity;
    case 'medal':
      return Award;
    case 'bullseye':
      return Target;
    case 'wand-magic-sparkles':
      return Sparkles;
    case 'calculator':
      return Calculator;
    case 'plus':
      return Plus;
    case 'crown':
      return Crown;
    case 'circle-xmark':
      return XCircle;
    case 'arrow-up':
      return ArrowUp;
    case 'book':
      return BookOpen;
    case 'calendar':
      return Calendar;
    case 'history':
      return History;
    default:
      return Info;
  }
}
