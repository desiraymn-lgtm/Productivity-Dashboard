create table if not exists tasks (
  id serial primary key,
  title text not null,
  status text not null default 'open' check (status in ('open', 'done')),
  priority text not null default 'medium' check (priority in ('low', 'medium', 'high')),
  due_date date,
  created_at timestamptz not null default now()
);

create table if not exists habits (
  id serial primary key,
  name text not null,
  created_at timestamptz not null default now()
);

create table if not exists habit_logs (
  id serial primary key,
  habit_id integer not null references habits(id) on delete cascade,
  log_date date not null,
  completed boolean not null default true,
  unique (habit_id, log_date)
);

create table if not exists notes (
  id serial primary key,
  content text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_habit_logs_habit_date on habit_logs (habit_id, log_date);
create index if not exists idx_tasks_status on tasks (status);

-- ---------- Books ----------

create table if not exists books (
  id serial primary key,
  title text not null,
  author text,
  cover_url text,
  status text not null default 'want' check (status in ('want', 'reading', 'finished')),
  start_date date,
  end_date date,
  notes text,
  created_at timestamptz not null default now()
);

-- ---------- 5-Year Plan (editable sections) ----------

create table if not exists plan_sections (
  id serial primary key,
  section_key text not null unique,
  title text not null,
  content text not null default '',
  sort_order integer not null default 0,
  updated_at timestamptz not null default now()
);

alter table plan_sections add column if not exists subtitle text;

insert into plan_sections (section_key, title, content, sort_order) values
  ('vision', 'Overall Vision', '', 0),
  ('year_1', 'Year 1', '', 1),
  ('year_2', 'Year 2', '', 2),
  ('year_3', 'Year 3', '', 3),
  ('year_4', 'Year 4', '', 4),
  ('year_5', 'Year 5', '', 5)
on conflict (section_key) do nothing;

-- Seeded from the user's Master 5-Year Plan doc. UPDATE (not INSERT) so this
-- is safe to re-run against a database that already has these rows.

update plan_sections set subtitle = 'Mission & Operating System', content = $$## Mission

Build financial independence and ownership through disciplined execution — running my own life and finances the way I run a project: clear objectives, tracked KPIs, and no dollar or hour without a job.

## The Five Domains

- **Career Growth** — $80K → $100K+ (floor) / $120K+ (stretch) by 2030, through documented wins and negotiated promotions — not job-hopping.
- **Finance & Investing** — Four separated buckets: emergency fund, business acquisition fund, retirement (401k + Roth IRA), and long-term brokerage.
- **Business Acquisition** — Buy a profitable "boring business" ($300K–$700K) via SBA 7(a) + possible seller financing, closing 2028–2029.
- **TikTok Content** — Document the real journey (career, budgeting, business search, moving) across 3 starting pillars, 2–3x/week.
- **Life Infrastructure** — Protect the routine that makes everything else possible: budget, gym, and a weekly 30-minute board meeting.

## Master KPI Dashboard (track monthly)

| KPI | Target |
|---|---|
| Income | $80K → $100K+ by 2029–30 |
| Savings rate | 30%+ of take-home |
| Business Acquisition Fund | Growing every month, no withdrawals |
| Credit utilization | Under 10% across all cards |
| Roth IRA | On pace for annual max |
| Business listings reviewed | 5–10/month |
| TikTok posting cadence | 2–3x/week, 3 active pillars |
| Net worth | Tracked quarterly |

## The One-Line Operating Principle

Every dollar and every hour gets assigned to one of the five domains — Career, Finance, Acquisition, Content, or Life Infrastructure — and nothing sits idle without a job.$$
where section_key = 'vision';

update plan_sections set subtitle = '2026 · Foundation', content = $$**Theme:** Set up every system so the next four years compound instead of scramble.

- [ ] Move out Dec 1, within a ~$1,500/mo all-in rent budget
- [ ] Automate monthly transfers: Roth IRA (~$625), Business Acquisition Fund ($1,000–1,800), brokerage with what is left
- [ ] Confirm 401k employer match % and contribute at least enough to capture it in full
- [ ] Book a free consult with the UH SBDC (1455 West Loop South, Suite 900 · (713) 752-8400)
- [ ] Start reviewing 5–10 business listings/month on BizBuySell — track SDE, multiple, and reason for sale
- [ ] Launch TikTok with your top 3 pillars, posting 2–3x/week
- [ ] Keep gym (M–Th) and weekend routine intact — do not let new projects erode it

**Income target:** $80K$$
where section_key = 'year_1';

update plan_sections set subtitle = '2027 · Positioning', content = $$**Theme:** Build the relationships and track record that make Years 3–4 possible.

- [ ] Push for a raise/promotion toward Senior PM — target $90K+
- [ ] Document 3–5 measurable wins every 6 months, update resume/LinkedIn quarterly
- [ ] Grow the Business Acquisition Fund to $35–45K
- [ ] Build relationships with 2+ SBA lenders and a business broker
- [ ] Narrow to 1–2 target industries based on what you have learned reviewing listings
- [ ] TikTok: complete the 90-day pillar review, expand what is working

**Income target:** $90K+$$
where section_key = 'year_2';

update plan_sections set subtitle = '2028 · Acquisition Window Opens', content = $$**Theme:** The fund and the relationships are ready — start writing offers.

- [ ] Grow the Business Acquisition Fund to $75–150K
- [ ] Actively evaluate businesses and make offers
- [ ] Possible close by end of year
- [ ] Keep all 5 credit cards under 10% utilization heading into financing
- [ ] Continue career track toward $100K+$$
where section_key = 'year_3';

update plan_sections set subtitle = '2029 · Close & Stabilize', content = $$**Theme:** Own the business, keep the day job as a buffer, protect what you built.

- [ ] Close the acquisition if not already done (SBA 7(a) + possible seller note)
- [ ] Keep your W2 through closing and 3–6 months into ownership as a transition buffer
- [ ] Retain 90%+ of the acquired customer/staff base through year one

**Income target:** $100K+ combined (W2 + business)$$
where section_key = 'year_4';

update plan_sections set subtitle = '2030–31 · Operate, Scale, Reassess', content = $$**Theme:** The first four years were about building the machine — this year, run it and decide what is next.

- [ ] Stabilize and grow the acquired business
- [ ] Reassess: reinvest profits into growth, consider a second acquisition, or scale back W2 involvement
- [ ] Revisit the $120K+ stretch income target
- [ ] Run a full annual "board meeting" across all 5 domains — recalibrate the next chapter$$
where section_key = 'year_5';

-- ---------- TikTok content plan ----------

create table if not exists tiktok_ideas (
  id serial primary key,
  pillar text not null,
  idea text not null,
  status text not null default 'idea' check (status in ('idea', 'planned', 'posted')),
  created_at timestamptz not null default now()
);

create table if not exists tiktok_vision (
  id serial primary key,
  content text not null default '',
  updated_at timestamptz not null default now()
);

insert into tiktok_vision (id, content) values (1, '') on conflict (id) do nothing;

update tiktok_vision set content = $$## Goal

Build an account documenting the real journey (career, budgeting, business search, moving) — content as a byproduct of the plan, not a competing project. Any income is upside, never a planning number.

## Starting Pillars (top 3 — expand later, not all at once)

- **Life Journey Series** ("26 & In Progress") — the throughline: budgeting, PMP, business search, moving out, real numbers and real setbacks.
- **Side Plot Saturdays** — your strongest concept; one new experience weekly (fencing, salsa, volunteering, tennis lessons, etc.) with a consistent, repeatable hook.
- **Style/Lifestyle Pillar** — whichever of your outfit/home series feels easiest to sustain (office fits or the apartment-furnishing series pairs naturally with your Dec 1 move).

Hold the rest of your pillar list (beauty, "brown coach," bag content) in reserve — add one at a time only once the first three feel sustainable, not draining.

## Content Approach

- Document, don't perform: "I'm 26, working a 9-5, trying to buy a business — here's what I'm learning" beats a polished pitch.
- Consistent recurring hook per series builds recognition — you already have good series names.
- Let the substance (PMP, business search, disciplined budget) lead — it is your realest differentiator from the broader lifestyle-account pool.

## Action Items

- [ ] Pick your top 3 pillars from your notes this week
- [ ] Post 2-3x/week to start (batch-filmed on weekends, per your schedule)
- [ ] Use the apartment move (Dec 1) as a natural content arc for the furnishing series
- [ ] Reassess after 60-90 days: which pillar is resonating, keep/cut/expand from there
- [ ] Treat all figures from any "income projection" as fantasy until you have 90 days of real data — do not budget around it

## KPIs

| Metric | Target |
|---|---|
| Posting cadence | 2-3x/week (Months 1-3) |
| Active pillars | 3 (Months 1-3), expand only after 90-day review |
| Review checkpoint | Day 90 |$$
where id = 1;

-- ---------- Business acquisition tracker ----------

create table if not exists business_prospects (
  id serial primary key,
  business_name text not null,
  industry text,
  stage text not null default 'researching' check (stage in ('researching', 'contacted', 'reviewing', 'passed')),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists business_notes (
  id serial primary key,
  content text not null,
  created_at timestamptz not null default now()
);

-- ---------- Budget: accounts, balance snapshots, paychecks, recurring bills ----------

drop table if exists budget_entries;

create table if not exists accounts (
  id serial primary key,
  name text not null,
  category text not null check (category in ('checking', 'savings', 'brokerage', 'retirement', 'credit_card')),
  created_at timestamptz not null default now()
);

create table if not exists account_balances (
  id serial primary key,
  account_id integer not null references accounts(id) on delete cascade,
  snapshot_date date not null,
  balance numeric(12, 2) not null default 0,
  unique (account_id, snapshot_date)
);

create table if not exists paychecks (
  id serial primary key,
  pay_date date not null,
  amount numeric(10, 2) not null default 0,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists recurring_bills (
  id serial primary key,
  name text not null,
  amount numeric(10, 2) not null default 0,
  due_day integer,
  created_at timestamptz not null default now()
);

-- ---------- Goals ----------

create table if not exists goals (
  id serial primary key,
  title text not null,
  notes text,
  status text not null default 'active' check (status in ('active', 'achieved')),
  achieved_at timestamptz,
  created_at timestamptz not null default now()
);

alter table goals add column if not exists category text;

-- ---------- Travel ----------

create table if not exists travel_spots (
  id serial primary key,
  place text not null,
  status text not null default 'want' check (status in ('want', 'been')),
  notes text,
  image_url text,
  visited_date date,
  created_at timestamptz not null default now()
);

-- ---------- Seed data ----------

insert into habits (name) values
  ('Bible reading'),
  ('Book reading'),
  ('Gym'),
  ('Vitamins')
on conflict do nothing;

insert into books (title, author, cover_url, status) values
  ('Rich AF', 'Vivian Tu', 'https://covers.openlibrary.org/b/isbn/9780593714911-L.jpg', 'want'),
  ('Girls That Invest', 'Simran Kaur', 'https://covers.openlibrary.org/b/isbn/9781119893783-L.jpg', 'want'),
  ('The Millionaire Next Door', null, 'https://covers.openlibrary.org/b/isbn/9780671015206-L.jpg', 'want'),
  ('The Four Agreements', null, 'https://covers.openlibrary.org/b/isbn/9781878424310-L.jpg', 'want'),
  ('Atomic Habits', null, 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg', 'want'),
  ('As a Man Thinketh', null, 'https://covers.openlibrary.org/b/isbn/9781585426386-L.jpg', 'want'),
  ('A New Way to Love Your Neighbor', 'Jada Edwards', 'https://covers.openlibrary.org/b/isbn/9781087789187-L.jpg', 'want'),
  ('The Mountain Is You', null, 'https://covers.openlibrary.org/b/isbn/9781949759228-L.jpg', 'want'),
  ('Ego Is the Enemy', null, 'https://covers.openlibrary.org/b/isbn/9781591847816-L.jpg', 'want')
on conflict do nothing;

-- Backfill cover_url for rows already seeded on an existing database
-- (the insert above only helps on a brand-new database).
update books set cover_url = 'https://covers.openlibrary.org/b/isbn/9780593714911-L.jpg' where title = 'Rich AF' and cover_url is null;
update books set cover_url = 'https://covers.openlibrary.org/b/isbn/9781119893783-L.jpg' where title = 'Girls That Invest' and cover_url is null;
update books set cover_url = 'https://covers.openlibrary.org/b/isbn/9780671015206-L.jpg' where title = 'The Millionaire Next Door' and cover_url is null;
update books set cover_url = 'https://covers.openlibrary.org/b/isbn/9781878424310-L.jpg' where title = 'The Four Agreements' and cover_url is null;
update books set cover_url = 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg' where title = 'Atomic Habits' and cover_url is null;
update books set cover_url = 'https://covers.openlibrary.org/b/isbn/9781585426386-L.jpg' where title = 'As a Man Thinketh' and cover_url is null;
update books set cover_url = 'https://covers.openlibrary.org/b/isbn/9781087789187-L.jpg' where title = 'A New Way to Love Your Neighbor' and cover_url is null;
update books set cover_url = 'https://covers.openlibrary.org/b/isbn/9781949759228-L.jpg' where title = 'The Mountain Is You' and cover_url is null;
update books set cover_url = 'https://covers.openlibrary.org/b/isbn/9781591847816-L.jpg' where title = 'Ego Is the Enemy' and cover_url is null;

insert into accounts (name, category) values
  ('Chase', 'checking'),
  ('Navy Federal', 'checking'),
  ('Discover High Yielding', 'savings'),
  ('Sofi', 'savings'),
  ('Charles Schwab', 'brokerage'),
  ('Roth IRA', 'retirement'),
  ('401K', 'retirement'),
  ('Discover It', 'credit_card'),
  ('Chase Freedom Unlimited', 'credit_card'),
  ('Capital One Venture X', 'credit_card'),
  ('American Express Gold', 'credit_card')
on conflict do nothing;

insert into recurring_bills (name, amount, due_day) values
  ('Storage Bill', 169.00, 8),
  ('Gym 1', 45.00, 8),
  ('Gym 2', 32.00, null),
  ('Apple Music', 9.99, 1),
  ('Iphone Space', 2.99, 2)
on conflict do nothing;

-- ---------- Gym (editable sections) ----------

create table if not exists gym_sections (
  id serial primary key,
  section_key text not null unique,
  title text not null,
  subtitle text,
  content text not null default '',
  sort_order integer not null default 0,
  updated_at timestamptz not null default now()
);

delete from gym_sections where section_key = 'progression';

insert into gym_sections (section_key, title, sort_order) values
  ('overview', 'Overview', 0),
  ('monday', 'Monday — Push (Heavy)', 1),
  ('tuesday', 'Tuesday — Pull + Pull-Up Progression', 2),
  ('wednesday', 'Wednesday — Rest / Active Recovery', 3),
  ('thursday', 'Thursday — Legs (Heavy)', 4),
  ('friday', 'Friday — Mat Pilates', 5),
  ('saturday', 'Saturday — Legs (Moderate)', 6),
  ('sunday', 'Sunday — Tennis Match', 7),
  ('rules', 'Rules That Make It Work', 8),
  ('meal_plan', 'Meal Plan (~1,800 kcal / ~140g protein)', 9),
  ('nutrition_habits', 'Habits That Decide the Result', 10)
on conflict (section_key) do nothing;

-- Seeded from the user's Fat-Loss Plan doc (Evolt 360 scan Nov 17, 2026;
-- plan built Nov 20, 2026, updated Nov 24, 2026). UPDATE (not INSERT) so
-- this is safe to re-run against a database that already has these rows.

update gym_sections set
  title = 'Overview',
  subtitle = 'Fat-Loss Plan — Built Nov 20, 2026',
  content = $$Built Fri Nov 20, 2026 from your Evolt 360 scan (Nov 17, 2026).

## Your Numbers (Nov 17 Scan)

- Weight: 157.6 lb | Height: 5'7" | Age: 26
- Body fat: 28.1% (44.3 lb fat mass) — flagged High, mostly torso and arms
- Lean body mass: 113.3 lb (Optimal) | Skeletal muscle: 62.6 lb (Optimal) — the muscle base is good
- BMR: 1,480 kcal | Total daily burn (TEE): ~2,279 kcal
- Visceral fat level 6 (Balanced), waist-to-hip 0.8 (Optimal), BWI 8.0/10, bio age 26

Starting Ledger stats were 151.2 lb / 26.0% — up ~6 lb since then. The muscle is there; this is a fat-loss job, not a rebuild. The plan protects the muscle while the fat comes off.

## The Targets

- **Goal:** 140 lb with muscle kept. If lean mass holds ~113 lb, 140 lb lands near 19–20% body fat. First milestone: 150 lb (~24–25% body fat).
- **Rate:** 0.5–1 lb/week — faster risks the pull-up goal and the muscle.
- **Calories:** ~1,800/day (burn is ~2,279, so a ~480 kcal deficit). The scan's suggested 1,480–1,580 equals BMR — too aggressive to sustain; 1,800 gets there a bit slower without tanking energy or training.
- **Protein:** ~140g/day (~1g per lb of goal weight) — the single most important number, protects the 113 lb of lean mass.
- **Carbs/fat:** ~160g carbs (timed around training), ~60g fat — don't chase these as hard as protein and total calories.
- **Steps:** 8,000–10,000/day. The 5:30am walk banks ~3,000–3,500 before breakfast.
- **Water:** ~2.5–3 L/day.

## Weekly Schedule

Same weekly rhythm, gym at 6:30pm. Changes from the last version: heavier top sets with progression, a short conditioning finisher Tue/Thu, pull-up work kept front and center.

| Day | Focus |
|---|---|
| Monday | Push (heavy) |
| Tuesday | Pull + pull-up progression |
| Wednesday | Rest / active recovery |
| Thursday | Legs (heavy) |
| Friday | Mat Pilates |
| Saturday | Legs (moderate) — second leg day |
| Sunday | Tennis match |

**Daily:** Morning walk 30 min (5:30am; 4:30am on 7:30-meeting days).$$
where section_key = 'overview';

update gym_sections set
  title = 'Monday — Push (Heavy)',
  subtitle = 'Chest / Shoulders / Triceps',
  content = $$| Exercise | Sets | Reps / Target |
|---|---|---|
| Flat Bench Press | 4 | 6–8 |
| Incline DB Press | 3 | 8–10 |
| Seated DB Shoulder Press | 3 | 8–10 |
| Lateral Raises | 3 | 12–15 |
| Cable/Machine Chest Fly | 3 | 12–15 |
| Tricep Rope Pushdown | 3 | 12–15 |
| Overhead Extension | 3 | To failure |

Top set first — heavier than before.

**Progression:** when you hit the top of the rep range on every set, add 2.5–5 lb next week.$$
where section_key = 'monday';

update gym_sections set
  title = 'Tuesday — Pull + Pull-Up Progression',
  subtitle = 'Back / Biceps',
  content = $$| Exercise | Sets | Reps / Target |
|---|---|---|
| Dead Hang | 3 | To failure (build toward 40s) |
| Band-Assisted Pull-Up | 4 | 5–8 (thinner band as you get stronger) |
| Negative Pull-Up | 3 | 5 (5-second lower) |
| Close-Grip Lat Pulldown | 3 | 8–10 |
| Seated Cable Row | 3 | 10–12 |
| Single-Arm DB Row | 3 | 10 per side |
| Face Pulls | 3 | 15 |
| DB Bicep Curl | 3 | 10–12 |
| Hammer Curl | 3 | To failure |

**Finisher:** 10 min incline treadmill walk, 12% grade, 3 mph.$$
where section_key = 'tuesday';

update gym_sections set
  title = 'Wednesday — Rest / Active Recovery',
  subtitle = 'No Gym',
  content = $$No gym session.

- Morning walk and daily steps only
- Stretching if you want it

Replaces the old Wednesday Pilates slot (moved to Friday) — keeps a recovery day between Pull and heavy Legs.$$
where section_key = 'wednesday';

update gym_sections set
  title = 'Thursday — Legs (Heavy)',
  subtitle = null,
  content = $$| Exercise | Sets | Reps / Target |
|---|---|---|
| Squat | 4 | 6–8 (top set heavy) |
| Romanian Deadlift | 4 | 8–10 |
| Hip Thrust | 3 | 10–12 |
| Walking Lunges | 3 | 10 per leg |
| Leg Press or Bulgarian Split Squat | 3 | 10–12 |
| Standing Calf Raise | 3 | 15–20 |
| Back Extensions | 3 | 12–15 |

**Finisher:** 8 rounds — 30 sec bike or rower sprint, 30 sec easy.$$
where section_key = 'thursday';

update gym_sections set
  title = 'Friday — Mat Pilates',
  subtitle = null,
  content = $$| Exercise | Sets | Reps / Target |
|---|---|---|
| Pilates Hundred | 1 | 100 pulses |
| Roll-Up | 3 | 8 |
| Single-Leg Stretch | 3 | 10 per side |
| Plank | 3 | 30–45 sec hold |
| Side Plank | 2 | 20–30 sec per side |
| Bird Dog | 3 | 8 per side |

Full circuit, moved from Wednesday. The old Friday light-upper day is dropped.$$
where section_key = 'friday';

update gym_sections set
  title = 'Saturday — Legs (Moderate)',
  subtitle = '+ Tennis, 10am–1pm',
  content = $$| Exercise | Sets | Reps / Target |
|---|---|---|
| Goblet Squat | 3 | 12–15 |
| Glute Bridge | 3 | 15 |
| Step-Ups | 3 | 10 per leg |
| Standing Calf Raise | 2 | 15–20 |
| Back Extensions | 3 | 12–15 |

This is a real leg day now, not optional — two leg days (Thu heavy + Sat moderate) against two upper days (Mon Push + Tue Pull).

Plus tennis, 10am–1pm. If the week truly beat you up, one skipped Saturday won't undo anything — just don't make it a habit.$$
where section_key = 'saturday';

update gym_sections set
  title = 'Sunday — Tennis Match',
  subtitle = 'Cardio Day',
  content = $$Cardio day. Warm up properly, cool down and stretch after.$$
where section_key = 'sunday';

update gym_sections set
  content = $$- Finishers are short on purpose — they add burn without wrecking recovery. Don't extend them.
- If a lift stalls 2 weeks in a row, check sleep and protein before changing the exercise.
- Weigh in 3–4 mornings/week (after bathroom, before food) and judge by the weekly average, not single days.
- Re-scan in 8–12 weeks to confirm fat mass is dropping and lean mass is holding.$$
where section_key = 'rules';

update gym_sections set
  content = $$Structure: 3 meals + 1 snack. Protein at every meal (~35–45g each). Carbs heaviest at lunch and the pre/post-workout window. Cook once, eat twice where possible.

## Breakfast (pick one, ~450 kcal / ~35g protein)

- Greek yogurt bowl: 1 cup nonfat Greek yogurt, 1 scoop whey stirred in, berries, 1 tbsp chia.
- Egg plate: 2 eggs + 3 egg whites scrambled, turkey sausage, 1 slice whole-grain toast, fruit.
- Protein oats: ½ cup oats cooked with 1 scoop whey, peanut butter (1 tbsp), banana half.

## Lunch (pick one, ~550 kcal / ~45g protein)

- Chicken power bowl: 5 oz grilled chicken, 1 cup rice, black beans ½ cup, corn, salsa, light cheese, greens.
- Salmon plate: 5 oz salmon, small sweet potato, green beans or asparagus.
- Turkey wrap + side salad: whole-grain wrap, 5 oz deli turkey or leftover chicken, cheese, veggies, mustard/light mayo; salad with light dressing.
- Leftovers from dinner (cook double).

## Pre-Workout Snack (~150–200 kcal)

Rice cakes + small banana, or a protein shake, or Greek yogurt cup. Eat 60–90 min before the 6:30pm gym session.

## Dinner (pick one, ~600 kcal / ~45g protein)

- Lean beef & veg: 5 oz sirloin or 93% lean ground beef, 1 cup rice or roasted potatoes, big veg side.
- Chicken stir-fry: 5–6 oz chicken, frozen stir-fry veg, 1 cup jasmine rice, light soy/garlic sauce.
- Shrimp or fish tacos: corn tortillas, cabbage slaw, light chipotle yogurt sauce, side of beans.
- Chicken soup/stew night: chicken, potatoes, carrots, celery — easy to meal-prep for 3 days.

## Sample Day (All-In)

- 5:30am: warm lemon-ginger water → walk
- Breakfast: Greek yogurt bowl (~450 kcal, 38g protein)
- Lunch: Chicken power bowl (~550 kcal, 46g protein)
- Snack: protein shake + banana (~200 kcal, 25g protein)
- Dinner: Chicken stir-fry (~600 kcal, 45g protein)
- Total: ~1,800 kcal, ~154g protein$$
where section_key = 'meal_plan';

update gym_sections set
  content = $$- Hit protein first, every meal. If the day goes sideways, calories matter more than perfection.
- Restaurant/potluck days: fill half the plate with protein + veg first, enjoy some of the rest, don't "make up for it" the next day.
- One flexible meal per week, planned (date night counts) — not a cheat day, just a meal.
- Sunday 20-min prep: cook chicken, rice, and one big pot meal; wash greens; portion snacks. This is what makes the week run itself.
- Alcohol: keep it occasional — it stalls fat loss more than the calories suggest (sleep + appetite).

## Grocery Staples

Chicken breast, salmon, lean ground beef/sirloin, shrimp, eggs + egg whites, nonfat Greek yogurt, whey protein, rice, oats, sweet potatoes, corn tortillas, black beans, berries, bananas, salad greens, frozen stir-fry veg, chia seeds, salsa, light dressings.$$
where section_key = 'nutrition_habits';

-- ---------- 5-Year Plan: restructure to 7 domains + confirmed numbers ----------
-- UPDATE (not INSERT) so this is safe to re-run against a database that
-- already has these rows.

update plan_sections set subtitle = 'Mission & Operating System', content = $$## Mission

Build financial independence and ownership through disciplined execution — running my own life and finances the way I run a project: clear objectives, tracked KPIs, and no dollar or hour without a job.

## The Seven Domains

- **Career Growth** — $80K → $100K+ (floor) / $120K+ (stretch) by 2030, through documented wins and negotiated promotions — not job-hopping.
- **Finance & Investing** — Four separated buckets: emergency fund, business acquisition fund, retirement (401k + Roth IRA), and long-term brokerage. Confirmed: $2,360.36 biweekly take-home, 75% 401k match (currently contributing 4% — check for a cap).
- **Business Acquisition** — Buy a profitable "boring business" ($300K–$700K) via SBA 7(a) + possible seller financing, closing 2028–2029.
- **Content (TikTok & Instagram)** — Document the real journey (career, budgeting, business search, moving) across 3 starting pillars, 2–3x/week. Cross-post to Instagram once the workflow feels easy.
- **Health & Wellness** — Protect the M–Th gym + weekend gym/tennis routine, a simple daily fiber/protein target, and a quarterly body/fitness check-in.
- **Growth & Reflection** — A sustainable reading pace, a regular Bible reading/study rhythm, and at least one unscheduled block a week.
- **Life Infrastructure** — Protect the routine that makes everything else possible: the Dec 1 move within ~$1,500/mo, and a weekly 30-minute board meeting.

## Priority Tiers — Not Everything Gets Equal Intensity

**Primary this year (tracked closely):**

- Career Growth
- Finance & Investing
- Business Acquisition

**Active, but lighter-touch:**

- Content (TikTok & Instagram)
- Health & Wellness

**Steady background (protect, don't neglect):**

- Growth & Reflection
- Life Infrastructure

Revisit this tiering at each quarterly board meeting.

## Master KPI Dashboard (track monthly)

| KPI | Target |
|---|---|
| Income | $80K → $100K+ by 2029–30 |
| Savings rate | 30%+ of take-home |
| Business Acquisition Fund | Growing every month, no withdrawals |
| Credit utilization | Under 10% across all cards |
| Roth IRA | On pace for annual max |
| Business listings reviewed | 5–10/month |
| TikTok posting cadence | 2–3x/week, 3 active pillars |
| Net worth | Tracked quarterly |

## The One-Line Operating Principle

Every dollar and every hour gets assigned to one of the seven domains — Career, Finance, Acquisition, Content, Health & Wellness, Growth & Reflection, or Life Infrastructure — and nothing sits idle without a job.$$
where section_key = 'vision';

update plan_sections set subtitle = '2026 · Foundation', content = $$**Theme:** Set up every system so the next four years compound instead of scramble.

- [ ] Move out Dec 1, within a ~$1,500/mo all-in rent budget
- [ ] Confirm the 401k match cap — 75% match confirmed; check whether it applies up to a specific % of pay (currently contributing 4%) and raise to the cap if under it
- [ ] Automate monthly transfers: Roth IRA (~$625), Business Acquisition Fund ($1,000–1,800), brokerage with what is left
- [ ] Book a free consult with the UH SBDC (1455 West Loop South, Suite 900 · (713) 752-8400)
- [ ] Start reviewing 5–10 business listings/month on BizBuySell — track SDE, multiple, and reason for sale
- [ ] Launch TikTok with your top 3 pillars, posting 2–3x/week
- [ ] Set a specific body/fitness goal and a simple daily fiber/protein target
- [ ] Set a sustainable reading pace and a Bible reading/study rhythm
- [ ] Keep gym (M–Th) and weekend routine intact — do not let new projects erode it

**Income target:** $80K
**Confirmed take-home:** $2,360.36 biweekly (~$5,114/mo gross-to-net on $80K)$$
where section_key = 'year_1';

update plan_sections set content = $$**Theme:** The first four years were about building the machine — this year, run it and decide what is next.

- [ ] Stabilize and grow the acquired business
- [ ] Reassess: reinvest profits into growth, consider a second acquisition, or scale back W2 involvement
- [ ] Revisit the $120K+ stretch income target
- [ ] Run a full annual "board meeting" across all seven domains — recalibrate the next chapter$$
where section_key = 'year_5';

-- ---------- Vending Business (editable sections) ----------

create table if not exists vending_sections (
  id serial primary key,
  section_key text not null unique,
  title text not null,
  subtitle text,
  content text not null default '',
  sort_order integer not null default 0,
  updated_at timestamptz not null default now()
);

insert into vending_sections (section_key, title, sort_order) values
  ('overview', 'Overview', 0),
  ('week1', 'Week 1 — Build the Legal Foundation', 1),
  ('week2', 'Week 2 — Money & Business Credit', 2),
  ('week3', 'Week 3 — The Machine & The Location', 3),
  ('week4', 'Week 4 — Launch & Learn Your Numbers', 4),
  ('budget', 'Startup Budget Summary', 5),
  ('pnl', 'P&L Template', 6)
on conflict (section_key) do nothing;

update vending_sections set subtitle = 'First, the simple explanations', content = $$**LLC** = a legal box you put your business in. If something goes wrong with the business, your personal money (savings, car, etc.) is protected — only the business's money is at risk.

**EIN** = a Social Security Number, but for your business. You need it to open a business bank account and file taxes. It's free from the IRS.

**Registered Agent** = a real person or address that agrees to receive official legal mail for your business. You can be your own registered agent if you have a reliable address.

**Business Credit** = a credit score, but for your business instead of you personally. It lets your business borrow money or get supplier terms later without using your personal credit.

**P&L (Profit & Loss Statement)** = one simple sentence turned into math: Money that came in − Money that went out = What you actually made. That's it.

## How This Connects to Your Bigger Plan

This vending machine isn't the business you're planning to acquire in 2028-2029 — it's practice. By running this for a year, you'll walk into that much bigger acquisition already knowing how to read a P&L, manage a business bank account, handle basic bookkeeping, and build business credit — skills that make you a stronger buyer, not just a stronger vending operator.$$
where section_key = 'overview';

update vending_sections set subtitle = 'Days 1–7 · ~$300–320', content = $$- [ ] Day 1 — Pick your LLC name. Check it's available at the Texas Secretary of State's website (SOSDirect business name search). Pick something simple, e.g. "[YourName] Vending LLC."
- [ ] Day 2 — Decide your registered agent. Your own home address (public record) or a paid service (~$50–150/year) for privacy.
- [ ] Day 3 — File your Certificate of Formation (Form 205) with the Texas Secretary of State online via SOSDirect. Cost: $300 (plus a ~2.7% card fee online). Processing: 5–7 business days, or $25 extra for next-day.
- [ ] Day 4 — While formation processes, write a simple Operating Agreement. Texas doesn't require filing this, but it protects your liability status.
- [ ] Day 5–6 — Wait for LLC approval. Use this time to research vending machine types and locations.
- [ ] Day 7 — Once approved, get your EIN. Go to IRS.gov, apply online — free and instant. You'll need your approved LLC paperwork.

**Week 1 cost:** ~$300–320$$
where section_key = 'week1';

update vending_sections set subtitle = 'Days 8–14 · ~$0–100', content = $$- [ ] Day 8 — Open a business checking account using your LLC documents + EIN. Keep this 100% separate from personal accounts.
- [ ] Day 9 — Get a business phone number (a free Google Voice number is fine) and keep your business name, address, and phone identical everywhere.
- [ ] Day 10 — Apply for a free D-U-N-S Number from Dun & Bradstreet — your business's official credit ID. Free, but can take up to 30 days.
- [ ] Day 11 — Apply for a Texas Sales Tax Permit (free) through the Texas Comptroller's website.
- [ ] Day 12 — Look into 1-2 "net-30" vendor accounts (Uline, Quill, Grainger) that report on-time payment to build your business credit file.
- [ ] Day 13 — Get a business credit card if you qualify (many small-business cards approve based on personal credit while the business is new — normal and fine).
- [ ] Day 14 — Check if Houston/Harris County requires a local permit for vending machines (varies by product type — call 311 or check the health department if perishable).

**Week 2 cost:** ~$0–100 (mostly free registrations; optional agent/card fees)$$
where section_key = 'week2';

update vending_sections set subtitle = 'Days 15–21 · ~$1,350–6,750', content = $$- [ ] Day 15 — Decide new vs. refurbished. New snack machine: $3,000–$5,500. Refurbished: $1,000–$3,500 — a reasonable way to learn without the biggest capital outlay.
- [ ] Day 16 — Decide your product type: snacks, drinks, or combo. Combo machines cost more (~$4,500–$7,500 new) but can perform better in mixed-traffic spots.
- [ ] Day 17 — Buy your machine. Ask about a warranty and whether it's cashless-payment-ready — cashless-capable machines lose meaningfully less revenue than cash-only ones.
- [ ] Day 18 — Find your first location. Best beginner spots: small offices, gyms, laundromats, apartment complexes, auto shops. A simple one-page placement letter is enough; commission arrangements typically run 0–25% of revenue or a small flat monthly fee.
- [ ] Day 19 — Get basic liability insurance for the machine and location.
- [ ] Day 20 — Buy your initial product stock. Budget $300–$600 for a full first fill.
- [ ] Day 21 — Schedule delivery and installation. Budget $50–350 depending on location.

**Week 3 cost:** ~$1,350–6,750 depending on new vs. refurbished — this is your single biggest expense in the whole 30 days.$$
where section_key = 'week3';

update vending_sections set subtitle = 'Days 22–30', content = $$- [ ] Day 22 — Install the machine. Test the payment system, make sure it's stocked and priced.
- [ ] Day 23 — Set up a simple P&L tracker (see the P&L Template section) — this is how you'll actually understand whether the business is working.
- [ ] Day 24–27 — Let it run. Check on it every couple of days. Note what's selling and what isn't.
- [ ] Day 28 — Do your first restock and record what you spent and what you collected.
- [ ] Day 29 — Fill in your first week's real P&L using actual numbers.
- [ ] Day 30 — Review: Did the location perform as hoped? Would you add a second machine, move this one, or adjust the product mix? Decide your next 30-day goal.$$
where section_key = 'week4';

update vending_sections set content = $$| Category | Low | High |
|---|---|---|
| LLC filing (Certificate of Formation) | $300 | $325 |
| Registered agent (if using a service) | $0 | $150 |
| EIN | $0 | $0 |
| Business bank account | $0 | $0 |
| D-U-N-S Number | $0 | $0 |
| Sales tax permit | $0 | $0 |
| Vending machine (refurbished to new) | $1,000 | $5,500 |
| Initial product stock | $300 | $600 |
| Delivery & installation | $50 | $350 |
| Insurance (first year, prorated) | $100 | $400 |
| **Total** | **~$1,750** | **~$7,325** |

A realistic, lean first-machine budget lands around **$3,000–$4,000** if you go refurbished and keep the extras minimal — well within your Business Acquisition Fund without touching your other goals.$$
where section_key = 'budget';

update vending_sections set content = $$Track this every month. It's the same math every time.

| Line | Example Month 1 |
|---|---|
| Revenue (total cash/card collected) | $400 |
| minus Cost of Goods Sold (what you paid for the snacks/drinks sold) | −$160 |
| = **Gross Profit** | $240 |
| minus Location fee/commission (if any) | −$40 |
| minus Restocking trips / mileage | −$20 |
| minus Software/cashless fees | −$15 |
| minus Insurance (monthly share) | −$25 |
| = **Net Profit (what you actually made)** | **$140** |

Vending machine profit margins typically run 6–15% of revenue once you account for everything — don't judge the business by revenue alone. Track this every single month from Day 1, even when the numbers are small — this is you learning to read a P&L using your own real business, a skill you'll need when evaluating businesses to acquire later.$$
where section_key = 'pnl';

-- ---------- Coast FI Tracker ----------

create table if not exists coast_fi_assumptions (
  id serial primary key,
  current_age integer not null default 26,
  target_age integer not null default 37,
  base_year integer not null default 2026,
  annual_return_pct numeric not null default 7,
  target_annual_spend numeric not null default 60000,
  current_balance numeric not null default 9600,
  annual_contribution_target numeric not null default 13100,
  updated_at timestamptz not null default now()
);

insert into coast_fi_assumptions (id) values (1) on conflict (id) do nothing;

create table if not exists coast_fi_monthly (
  id serial primary key,
  month_key text not null unique,
  at_match_cap boolean,
  roth_contribution_made boolean,
  roth_contribution_amount numeric,
  combined_balance numeric,
  created_at timestamptz not null default now()
);

-- ---------- Goals: action items from the updated 5-Year Plan ----------

insert into goals (title, notes, category) values
  ('Document 3-5 measurable wins every 6 months', 'Dollars managed, % costs cut, team size, project value — not just responsibilities.', 'Career'),
  ('Update resume/LinkedIn quarterly', 'Keep it current with your measurable wins.', 'Career'),
  ('Build relationships with senior leadership', 'Over the next 6-12 months in your new role, before pursuing the next move.', 'Career'),
  ('Research Senior PM / Program Manager pay in Houston', 'So you know your target number before the next negotiation.', 'Career'),
  ('Negotiate using PMP + dual-degree + measurable outcomes', 'At each performance review.', 'Career'),
  ('Consider one additional credential', 'Only if clearly tied to your target industry (e.g. Lean Six Sigma) — don''t collect certifications for their own sake.', 'Career'),
  ('Confirm the 401k match cap', '75% match confirmed — find out if it applies up to a specific % of pay, and raise your contribution (currently 4%) to the cap if you''re under it.', 'Wealth'),
  ('Automate monthly transfers', 'Roth IRA (~$625/mo), Business Acquisition Fund ($1,000-1,800/mo), brokerage with what''s left.', 'Wealth'),
  ('Route raises to the Acquisition Fund first', 'After each raise, before lifestyle adjusts upward.', 'Wealth'),
  ('Re-confirm emergency fund covers 3-6 months', 'Once you know your real post-move Houston budget.', 'Wealth'),
  ('Book a free consult with the UH SBDC', '1455 West Loop South, Suite 900 · (713) 752-8400 — no-cost advising on valuation, financing, and planning.', 'Entrepreneurship'),
  ('Learn SDE vs. EBITDA', 'SDE is the standard metric for small "main street" acquisitions.', 'Entrepreneurship'),
  ('Review 5-10 business listings a month', 'BizBuySell and similar sites — track revenue, SDE, multiple, customer concentration, owner hours, and reason for sale.', 'Entrepreneurship'),
  ('Build relationships with SBA lenders and a broker', '1-2 SBA lenders and a business broker over the next 12-18 months.', 'Entrepreneurship'),
  ('Narrow to 1-2 target industries', 'By end of 2027, based on what you''re learning from listings.', 'Entrepreneurship'),
  ('Keep all credit cards low-utilization', 'Avoid new debt in the 12 months before applying for acquisition financing.', 'Entrepreneurship'),
  ('Actively evaluate and make offers', 'By 2028 — target closing by 2028-2029.', 'Entrepreneurship'),
  ('Keep your W2 through the acquisition', 'And likely 3-6 months into ownership as a transition buffer.', 'Entrepreneurship'),
  ('Pick your top 3 TikTok pillars', 'From your notes — do this this week.', 'Personal Development'),
  ('Post 2-3x/week to start', 'Batch-filmed on weekends, per your schedule.', 'Personal Development'),
  ('Use the Dec 1 move as a content arc', 'A natural arc for the apartment-furnishing series.', 'Personal Development'),
  ('Reassess pillars after 60-90 days', 'Keep, cut, or expand from there.', 'Personal Development'),
  ('Start cross-posting to Instagram Reels', 'Once posting feels routine, past the 90-day mark — same footage, no new filming.', 'Personal Development'),
  ('Treat income projections as fantasy', 'Don''t budget around any figure until you have 90 days of real data.', 'Personal Development'),
  ('Set a specific body/fitness goal', 'Strength, composition, endurance — whatever it actually is for you. Revisit quarterly.', 'Health & Wellness'),
  ('Set a daily fiber and protein target', 'Simple enough to glance at, not manage like a project.', 'Health & Wellness'),
  ('Protect the M-Th gym + weekend routine', 'Keep it as the floor — don''t let other pillars erode it.', 'Health & Wellness'),
  ('Batch-prep or plan meals loosely', 'Around your weekly schedule so fiber/protein goals don''t depend on willpower every night.', 'Health & Wellness'),
  ('Set a sustainable reading pace', 'A book a month or a quarter — pick what''s actually sustainable, not aspirational.', 'Personal Development'),
  ('Set a Bible reading/study rhythm', 'One that fits your actual week — consistency over volume.', 'Spirituality'),
  ('Protect one unscheduled block a week', 'Not assigned to any of the other pillars.', 'Meaning & Purpose'),
  ('Move out Dec 1 within budget', '~$1,500/mo all-in rent budget.', 'Wealth'),
  ('Reserve weeknight windows for one project at a time', 'Post-gym (~1-1.5 hrs) goes to light acquisition research or content batching — not both every night.', 'Entrepreneurship'),
  ('Sunday 30-minute board meeting', 'Review budget, fund balances, and deal/content progress.', 'Wealth')
on conflict do nothing;

-- ---------- Travel: wishlist destinations with photos ----------
-- All added as status = 'want'. Photos are real Wikimedia Commons files,
-- hotlinked via Commons' Special:FilePath redirect (stable, no
-- hash-guessing involved). travel_spots has no unique constraint on
-- `place`, so each insert is guarded with a "not exists" check.

insert into travel_spots (place, status, image_url)
select 'Costa Rica', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/CostaRica_ManuelAntonioNationalPark_EspadillaSur_Pano_(pixinn.net).jpg'
where not exists (select 1 from travel_spots where place = 'Costa Rica');

insert into travel_spots (place, status, image_url)
select 'Saint Lucia', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/PetitPiton.JPG'
where not exists (select 1 from travel_spots where place = 'Saint Lucia');

insert into travel_spots (place, status, image_url)
select 'U.S. Virgin Islands', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/St_John_Trunk_Bay_3.jpg'
where not exists (select 1 from travel_spots where place = 'U.S. Virgin Islands');

insert into travel_spots (place, status, image_url)
select 'Banff, Canada', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/1_lake_louise_pano_2019.jpg'
where not exists (select 1 from travel_spots where place = 'Banff, Canada');

insert into travel_spots (place, status, image_url)
select 'Toronto, Canada', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Toronto_Skyline.jpg'
where not exists (select 1 from travel_spots where place = 'Toronto, Canada');

insert into travel_spots (place, status, image_url)
select 'Mexico City', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Zocalo_cathedral.jpg'
where not exists (select 1 from travel_spots where place = 'Mexico City');

insert into travel_spots (place, status, image_url)
select 'Guatemala', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Volcan_de_Agua,_Antigua_(4137249125).jpg'
where not exists (select 1 from travel_spots where place = 'Guatemala');

insert into travel_spots (place, status, image_url)
select 'Turkey', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Hot_air_balloons_over_Cappadocia_1.jpg'
where not exists (select 1 from travel_spots where place = 'Turkey');

insert into travel_spots (place, status, image_url)
select 'Dubai', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Burj_Dubai_001.jpg'
where not exists (select 1 from travel_spots where place = 'Dubai');

insert into travel_spots (place, status, image_url)
select 'London', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Clock_Tower_-_Palace_of_Westminster,_London_-_September_2006.jpg'
where not exists (select 1 from travel_spots where place = 'London');

insert into travel_spots (place, status, image_url)
select 'Paris', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Tour_Eiffel_Wikimedia_Commons.jpg'
where not exists (select 1 from travel_spots where place = 'Paris');

insert into travel_spots (place, status, image_url)
select 'Spain', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Sagrada_Familia_02.jpg'
where not exists (select 1 from travel_spots where place = 'Spain');

insert into travel_spots (place, status, image_url)
select 'Italy', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Colosseo_di_Roma_panoramic.jpg'
where not exists (select 1 from travel_spots where place = 'Italy');

insert into travel_spots (place, status, image_url)
select 'Colorado (US)', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Moraine_Park_Valley,_Rocky_Mountain_National_Park.jpg'
where not exists (select 1 from travel_spots where place = 'Colorado (US)');

insert into travel_spots (place, status, image_url)
select 'Brazil', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Christ_the_Redeemer_-_Cristo_Redentor.jpg'
where not exists (select 1 from travel_spots where place = 'Brazil');

insert into travel_spots (place, status, image_url)
select 'Utah', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Delicate_Arch_in_Arches_NP_1.jpg'
where not exists (select 1 from travel_spots where place = 'Utah');

insert into travel_spots (place, status, image_url)
select 'Oregon', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Multnomah_Falls_on_2_August_2012.jpg'
where not exists (select 1 from travel_spots where place = 'Oregon');

insert into travel_spots (place, status, image_url)
select 'Hawaii', 'want', 'https://commons.wikimedia.org/wiki/Special:FilePath/Waikiki_Beach_(2024)-L1004709.jpg'
where not exists (select 1 from travel_spots where place = 'Hawaii');

-- ---------- TikTok: "27 & In Progress" brand/content plan (editable sections) ----------
-- Replaces the old single tiktok_vision blob with the same
-- section-card pattern as gym_sections/vending_sections, since this plan
-- is now big enough to need its own collapsible cards.

create table if not exists tiktok_sections (
  id serial primary key,
  section_key text not null unique,
  title text not null,
  subtitle text,
  content text not null default '',
  sort_order integer not null default 0,
  updated_at timestamptz not null default now()
);

insert into tiktok_sections (section_key, title, subtitle, sort_order) values
  ('brand', 'Brand Overview', '27 & In Progress', 0),
  ('series', 'Content Series', null, 1),
  ('rhythm', 'Weekly Posting Rhythm', null, 2),
  ('gear', 'Gear & Editing', null, 3),
  ('travel', 'Business Trips & China Content', null, 4),
  ('privacy', 'Privacy & Safety Checklist', null, 5),
  ('launch', 'Launch Checklist', null, 6)
on conflict (section_key) do nothing;

update tiktok_sections set
  content = $$**27 & In Progress** is a lifestyle page about a young project manager in Houston living fully every day of the week, not just on weekends. It's built from four recurring series: work style, weeknights, Saturdays, and advice.

- **Platforms:** TikTok, Instagram Reels and carousels, and YouTube
- **Brand thread:** every series exit uses a number tied to making the most of your time (40 hours, 120 hours, 52 Saturdays)
- **Brand slogans:** "Figuring it out, fabulously." · "Not finished. Just getting started." · "A work in progress with great outfits."
- **Goal:** grow an audience on TikTok and Instagram and turn it into income through brand deals$$
where section_key = 'brand';

update tiktok_sections set
  content = $$Five series cover the whole week, and each one opens and closes with the same lines every episode so viewers recognize it fast.

| Series | What it covers | Intro | Exit |
|---|---|---|---|
| Dressed to Desk | Office OOTDs, fit checks, what's in my bag | "Fit check before the desk check. It's Dressed to Desk." | "40 hours a week in the office, and I'm looking good for every one." |
| The Desk Diva Diaries ♡ | Day in the life of a project manager: commute, lunch, clocking out | "Coffee's hot, the calendar's full, and so is my confidence. Welcome back to the Desk Diva Diaries." | Same as Dressed to Desk |
| 5 Till ATE | After-work outfits and weeknight activities | "Clocked out at 5, but the day's still alive. It's 5 Till ATE, weeknight living." | "120 hours in a work week, and I'm not wasting the good ones." |
| Side Plot Saturdays | One new activity around Houston each Saturday, numbered as episodes | "Main plot's on pause. It's Side Plot Saturday." | "52 Saturdays a year, and I'm making every one a new episode." |
| Brown Girl Blueprint | Advice and coaching | Not written yet | Not written yet |

**Slogans to use in captions and on-screen text:**

- **Dressed to Desk:** "Corporate, but make it cute." · "Managing projects and serving looks."
- **5 Till ATE:** "Don't save the slay for Saturday." · "Weekday, but make it a weekend."
- **Side Plot Saturdays:** "Not the main plot, but definitely the best part." · "Saturdays are for side quests."

**Episode formats:**

- **Dressed to Desk:** hook, outfit piece by piece with where it's from, why it works, then "Would you wear this to your office?"
- **Desk Diva Diaries:** morning routine, commute, a vague work snapshot, lunch, clock hits 5, then a transition into 5 Till ATE.
- **5 Till ATE:** clock-out moment, outfit switch-up, tonight's plan, the activity, then the exit line.
- **Side Plot Saturdays:** name the activity, quick fit check, honest reactions including the fails, rating out of 10 plus cost, then tease next week.$$
where section_key = 'series';

update tiktok_sections set
  content = $$The target is 4 to 6 posts a week, filmed in batches and cross-posted to Instagram Reels.

| Day | Series | Posts |
|---|---|---|
| Weekday mornings | Dressed to Desk or Desk Diva Diaries | 2–3 |
| Weekday evenings | 5 Till ATE (gym or Pilates nights count) | 1–2 |
| Saturday or Sunday | Side Plot Saturdays | 1 |

On Instagram, add carousels for outfit breakdowns and "Houston side plots" roundups.$$
where section_key = 'rhythm';

update tiktok_sections set
  content = $$The current kit handles vlogging well; the main upgrade is a camera with a bigger sensor for outfit and sit-down shots.

| Gear | Use it for | Status |
|---|---|---|
| DJI Osmo Pocket 3 | Walking shots, travel, Side Plot Saturdays | Own |
| Canon G7X Mark II | Backup camera, quick clips | Own |
| DJI mic | Voiceovers and talking to camera | Own |
| Sony ZV-E10 + 16–50mm lens | Outfits, Dressed to Desk, tripod shots | Considering (pawn shop, about $525; aim for $475–500) |
| LED light or soft panel | Get-ready and indoor videos | To buy ($40–80) |
| Fast prime lens (Sony 11mm f/1.8 or Sigma 16mm f/1.4) | Blurry background | Later |

**Editing skills to learn first:** trimming clips to 1–3 seconds, recording voiceovers, adding and checking captions, music at 10–20% volume, and cut-on-movement transitions. Pick one app (CapCut, InShot or Edits) and stick with it.

**Shooting habits:** film vertically, hold each clip a few seconds longer than needed, and grab extra B-roll (coffee, shoes, skyline).

**Voiceovers:** for each video, send the series, a clip list in order, the length (30 seconds is about 75 words), details to include, and the vibe.$$
where section_key = 'gear';

update tiktok_sections set
  content = $$Business-trip content is fine if it shows the experience, not the business. Check the company's social media policy, or ask your manager, before posting.

**Keep off camera:** company name, logo or badge, laptop screens and documents, meeting rooms, client and supplier sites, factory floors, coworkers who haven't agreed to be filmed, and who you're meeting.

**Safe video ideas:** what I pack for a work trip, airport fits, hotel room tour, room service and local food reviews, getting ready for a work dinner, and "5 Till ATE: out-of-town edition."

**China extras:** a 14-hour flight survival routine, trying food I can't pronounce, how paying works there (Alipay and WeChat Pay), a convenience store haul, the high-speed train, and a nighttime walk after work.

**China logistics:** TikTok, Instagram and Google are blocked there. Check with IT about an eSIM or VPN on work devices, film everything during the trip, and post once you're home. Ask before filming people up close.$$
where section_key = 'travel';

update tiktok_sections set
  content = $$The goal is that viewers can't find your job, company, home address or phone number, even if the page takes off.

- [ ] Search your own name plus "Houston" and note what comes up
- [ ] Opt out of people-search sites (Whitepages, Spokeo, BeenVerified, Radaris, TruePeopleSearch), or pay a removal service such as DeleteMe, Incogni or Optery
- [ ] Set up Google's "Results about you" alerts
- [ ] Lock down LinkedIn: limit public visibility and drop the company name from your headline
- [ ] Make personal Instagram, Facebook and Venmo private
- [ ] Use a creator name with no last name
- [ ] Create a brand-only email, a Google Voice number, and a PO box or virtual mailbox for PR packages
- [ ] Turn off location tags and post with a delay, especially for regular spots like the gym
- [ ] Before posting, check every video for office exteriors, badges, logos, street signs, license plates, mail and reflections
- [ ] After you move, run data-broker removals again a few months later$$
where section_key = 'privacy';

update tiktok_sections set
  content = $$Work through these in order to get the first episodes posted in January.

- [ ] Lock in the handle and creator name on TikTok, Instagram and YouTube
- [ ] Finish the privacy setup above before the first post
- [ ] Decide on the camera purchase and buy a light
- [ ] Choose an editing app and practice the five core skills
- [ ] Write the Brown Girl Blueprint intro, exit and episode format
- [ ] Film and post the first 5 Till ATE, Dressed to Desk and Side Plot Saturday episodes
- [ ] Batch-film a week of content and keep the 4–6 posts a week rhythm
- [ ] Review after 30 days: which series and hooks got the most views, saves and comments$$
where section_key = 'launch';
