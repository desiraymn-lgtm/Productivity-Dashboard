import { sql } from '@/lib/db';
import TiktokSectionEditor from '@/components/TiktokSectionEditor';
import AddTiktokForm from '@/components/AddTiktokForm';
import TiktokBoard from '@/components/TiktokBoard';
import type { TiktokIdea, TiktokSection } from '@/lib/types';

export const dynamic = 'force-dynamic';

export default async function TiktokPage() {
  const [sections, ideas] = (await Promise.all([
    sql`select * from tiktok_sections order by sort_order asc`,
    sql`select * from tiktok_ideas order by created_at asc`,
  ])) as [TiktokSection[], TiktokIdea[]];

  return (
    <div className="page-wrap">
      <div className="page-head">
        <h1>TikTok Plan</h1>
        <p>27 &amp; In Progress — the brand, the content series, and the idea bank.</p>
      </div>
      <div className="plan-timeline">
        {sections.map((section) => (
          <TiktokSectionEditor key={section.id} section={section} />
        ))}
      </div>
      <h2 className="section-title">Idea Bank</h2>
      <AddTiktokForm />
      <TiktokBoard ideas={ideas} />
    </div>
  );
}
