'use client';

import { useState } from 'react';
import { updatePlanSection } from '@/app/actions';
import { RichText } from '@/lib/richtext';
import type { PlanSection } from '@/lib/types';

export default function PlanSectionEditor({ section, index }: { section: PlanSection; index?: number }) {
  const [isOpen, setIsOpen] = useState(false);
  const [isEditing, setIsEditing] = useState(false);
  const saveWithKey = updatePlanSection.bind(null, section.section_key);

  return (
    <div className="plan-year-card">
      <button type="button" className="plan-year-head" onClick={() => setIsOpen((v) => !v)}>
        <div className="plan-year-title-group">
          {index != null && <span className="plan-year-badge">{index}</span>}
          <div>
            <h2>{section.title}</h2>
            {section.subtitle && <span className="plan-year-subtitle">{section.subtitle}</span>}
          </div>
        </div>
        <span className={`plan-year-chevron${isOpen ? ' is-open' : ''}`} aria-hidden="true">
          ▾
        </span>
      </button>

      {isOpen && (
        <div className="plan-year-body">
          <div className="save-row" style={{ marginBottom: isEditing ? 10 : 0 }}>
            <button
              type="button"
              className="plan-edit-toggle"
              onClick={(e) => {
                e.stopPropagation();
                setIsEditing((v) => !v);
              }}
            >
              {isEditing ? 'Cancel' : 'Edit'}
            </button>
          </div>

          {isEditing ? (
            <form
              action={async (formData: FormData) => {
                await saveWithKey(formData);
                setIsEditing(false);
              }}
            >
              <textarea
                name="content"
                defaultValue={section.content}
                rows={14}
                placeholder={
                  section.section_key === 'vision'
                    ? 'Write your overall 5-year vision here…'
                    : `What do you want to accomplish in ${section.title.toLowerCase()}?`
                }
              />
              <div className="save-row">
                <button type="submit">Save</button>
              </div>
            </form>
          ) : section.content.trim() ? (
            <div className="richtext">
              <RichText content={section.content} />
            </div>
          ) : (
            <p className="empty">Nothing here yet — click Edit to add it.</p>
          )}
        </div>
      )}
    </div>
  );
}
