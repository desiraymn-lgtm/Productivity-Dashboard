import { toggleTask, deleteTask } from '@/app/actions';
import AddTaskForm from './AddTaskForm';
import { ChecklistIcon } from './icons';
import { formatDate } from '@/lib/dates';
import type { Task } from '@/lib/types';

export default function TaskList({ tasks }: { tasks: Task[] }) {
  const open = tasks.filter((t) => t.status === 'open');
  const done = tasks.filter((t) => t.status === 'done');

  const high = open.filter((t) => t.priority === 'high');
  const medium = open.filter((t) => t.priority === 'medium');
  const low = open.filter((t) => t.priority === 'low');

  return (
    <section className="card">
      <div className="card-head">
        <span className="card-head-label">
          <span className="card-icon">
            <ChecklistIcon />
          </span>
          <h2>Tasks</h2>
        </span>
        <span className="tally">{open.length} open</span>
      </div>

      <AddTaskForm />

      {tasks.length === 0 && <p className="empty">No tasks yet. Add the first one above.</p>}

      <TaskGroup label="High priority" tasks={high} defaultOpen />
      <TaskGroup label="Medium priority" tasks={medium} />
      <TaskGroup label="Low priority" tasks={low} />

      {done.length > 0 && (
        <details className="done-drawer">
          <summary>{done.length} completed</summary>
          <div className="task-table-wrap">
            <table className="task-table">
              <tbody>
                {done.map((task) => (
                  <TaskRow key={task.id} task={task} />
                ))}
              </tbody>
            </table>
          </div>
        </details>
      )}
    </section>
  );
}

function TaskGroup({
  label,
  tasks,
  defaultOpen = false,
}: {
  label: string;
  tasks: Task[];
  defaultOpen?: boolean;
}) {
  if (tasks.length === 0) return null;

  return (
    <details className="task-group" open={defaultOpen}>
      <summary>
        {label} <span className="task-group-count">{tasks.length}</span>
      </summary>
      <div className="task-table-wrap">
        <table className="task-table">
          <tbody>
            {tasks.map((task) => (
              <TaskRow key={task.id} task={task} />
            ))}
          </tbody>
        </table>
      </div>
    </details>
  );
}

function TaskRow({ task }: { task: Task }) {
  const toggleWithId = toggleTask.bind(null, task.id, task.status);
  const deleteWithId = deleteTask.bind(null, task.id);

  return (
    <tr className={task.status === 'done' ? 'is-done' : ''}>
      <td className="task-table-check">
        <form action={toggleWithId}>
          <button
            type="submit"
            className={`checkbox${task.status === 'done' ? ' is-checked' : ''}`}
            aria-label={task.status === 'done' ? 'Mark as open' : 'Mark as done'}
          >
            {task.status === 'done' ? '✓' : ''}
          </button>
        </form>
      </td>
      <td className="task-table-title">
        <span className={`priority-dot priority-${task.priority}`} aria-hidden="true" />
        {task.title}
      </td>
      <td className="task-table-due">{task.due_date ? formatDate(task.due_date) : '—'}</td>
      <td className="task-table-actions">
        <form action={deleteWithId}>
          <button type="submit" className="row-delete" aria-label="Delete task">
            ×
          </button>
        </form>
      </td>
    </tr>
  );
}
