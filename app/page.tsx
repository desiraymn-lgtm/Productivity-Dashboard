import Link from 'next/link';
import { sql } from '@/lib/db';
import { currentDateKey, currentLocalDate, formatDate } from '@/lib/dates';

// Always hit the database fresh — this is a personal dashboard, not a marketing page.
export const dynamic = 'force-dynamic';

export default async function HomePage() {
  const today = currentDateKey();

  const [
    [taskRow],
    [habitRow],
    [noteRow],
    [netWorthRow],
    [bookRow],
    [goalRow],
    [travelRow],
    [tiktokRow],
    [businessRow],
    [gymRow],
    [vendingRow],
    [planRow],
  ] = await Promise.all([
    sql`select count(*) filter (where status = 'open') as open, count(*) as total from tasks`,
    sql`
      select
        (select count(*) from habits) as total,
        (select count(distinct habit_id) from habit_logs where log_date = ${today}) as done
    `,
    sql`select count(*) as total from notes`,
    sql`
      select sum(case when a.category <> 'credit_card' then ab.balance else -ab.balance end)::float as net_worth
      from account_balances ab
      join accounts a on a.id = ab.account_id
      where ab.snapshot_date = (select max(snapshot_date) from account_balances)
    `,
    sql`select count(*) filter (where status = 'reading') as reading, count(*) as total from books`,
    sql`select count(*) filter (where status = 'active') as active, count(*) as total from goals`,
    sql`select count(*) filter (where status = 'been') as been, count(*) as total from travel_spots`,
    sql`select count(*) as total from tiktok_ideas`,
    sql`select count(*) as total from business_prospects`,
    sql`select to_char(max(updated_at), 'YYYY-MM-DD"T"HH24:MI:SS') as updated_at from gym_sections`,
    sql`select to_char(max(updated_at), 'YYYY-MM-DD"T"HH24:MI:SS') as updated_at from vending_sections`,
    sql`select count(*) as total from plan_sections where section_key <> 'vision'`,
  ]);

  // Separate and fault-tolerant so Home still loads if the Investing tables
  // haven't been created in the database yet.
  const holdingsCount = await sql`select count(*) as total from investment_holdings`
    .then((rows) => Number(rows[0]?.total ?? 0))
    .catch(() => null);

  const dateLabel = currentLocalDate().toLocaleDateString('en-US', {
    weekday: 'long',
    month: 'long',
    day: 'numeric',
  });

  const netWorth = netWorthRow?.net_worth as number | null;

  const tiles = [
    {
      href: '/today',
      label: 'Today',
      stat: `${taskRow.open} task${taskRow.open === '1' ? '' : 's'} open`,
      sub: `${habitRow.done}/${habitRow.total} habits done · ${noteRow.total} notes kept`,
    },
    {
      href: '/daily',
      label: 'Daily Tracker',
      stat: `${habitRow.done}/${habitRow.total} done today`,
      sub: 'Week and month views of every habit',
    },
    {
      href: '/budget',
      label: 'Budget',
      stat: netWorth != null ? formatCurrency(netWorth) : 'No snapshot yet',
      sub: 'Net worth, paychecks & Coast FI',
    },
    {
      href: '/investing',
      label: 'Investing',
      stat:
        holdingsCount == null
          ? 'Set up tables to start'
          : `${holdingsCount} holding${holdingsCount === 1 ? '' : 's'} tracked`,
      sub: 'Brokerage, Roth IRA, crypto & IPO watch',
    },
    {
      href: '/five-year-plan',
      label: '5-Year Plan',
      stat: `${planRow.total} domain${planRow.total === '1' ? '' : 's'} mapped`,
      sub: 'The long view, broken into years',
    },
    {
      href: '/gym',
      label: 'Gym',
      stat: 'Fat-loss plan',
      sub: gymRow.updated_at ? `Updated ${formatDate(gymRow.updated_at)}` : 'Not set up yet',
    },
    {
      href: '/books',
      label: 'Books',
      stat: `${bookRow.reading} reading`,
      sub: `${bookRow.total} on the shelf`,
    },
    {
      href: '/goals',
      label: 'Goals',
      stat: `${goalRow.active} active`,
      sub: `${goalRow.total} tracked overall`,
    },
    {
      href: '/travel',
      label: 'Travel',
      stat: `${travelRow.been} visited`,
      sub: `${travelRow.total} on the list`,
    },
    {
      href: '/tiktok',
      label: 'TikTok Plan',
      stat: `${tiktokRow.total} idea${tiktokRow.total === '1' ? '' : 's'}`,
      sub: 'Content pillars & pipeline',
    },
    {
      href: '/business',
      label: 'Business',
      stat: `${businessRow.total} prospect${businessRow.total === '1' ? '' : 's'}`,
      sub: 'Vending route leads',
    },
    {
      href: '/vending',
      label: 'Vending',
      stat: 'Business plan',
      sub: vendingRow.updated_at ? `Updated ${formatDate(vendingRow.updated_at)}` : 'Not set up yet',
    },
  ];

  return (
    <div className="page-wrap">
      <div className="home-hero">
        <span className="ledger-eyebrow">Welcome back</span>
        <h1>{dateLabel}</h1>
        <p>Every part of the ledger, one tap away.</p>
      </div>

      <div className="home-grid">
        {tiles.map((tile) => (
          <Link key={tile.href} href={tile.href} className="home-tile">
            <span className="home-tile-label">{tile.label}</span>
            <span className="home-tile-stat">{tile.stat}</span>
            <span className="home-tile-sub">{tile.sub}</span>
          </Link>
        ))}
      </div>
    </div>
  );
}

function formatCurrency(amount: number): string {
  return amount.toLocaleString('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 });
}
