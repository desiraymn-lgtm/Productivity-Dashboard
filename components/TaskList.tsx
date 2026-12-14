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
          <ul className="task-list">
            {done.map((task) => (
              <TaskRow key={task.id} task={task} />
            ))}
          </ul>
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
      <ul className="task-list">
        {tasks.map((task) => (
          <TaskRow key={task.id} task={task} />
        ))}
      </ul>
    </details>
  );
}

function TaskRow({ task }: { task: Task }) {
  const toggleWithId = toggleTask.bind(null, task.id, task.status);
  const deleteWithId = deleteTask.bind(null, task.id);

  return (
    <li className={`task-row${task.status === 'done' ? ' is-done' : ''}`}>
      <form action={toggleWithId}>
        <button type="submit" className="checkbox" aria-label={task.status === 'done' ? 'Mark as open' : 'Mark as done'}>
          {task.status === 'done' ? '✓' : ''}
        </button>
      </form>

      <div className="task-body">
        <span className="task-title">{task.title}</span>
        <span className="task-meta-row">
          <span className={`priority-pill priority-${task.priority}`}>{task.priority}</span>
          {task.due_date && <span className="task-due">due {formatDate(task.due_date)}</span>}
        </span>
      </div>

      <form action={deleteWithId}>
        <button type="submit" className="row-delete" aria-label="Delete task">
          ×
        </button>
      </form>
    </li>
  );
}
