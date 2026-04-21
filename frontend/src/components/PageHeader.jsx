import { ArrowLeft } from 'lucide-react';
import { useNavigate } from 'react-router-dom';

export default function PageHeader({ title }) {
  const navigate = useNavigate();

  return (
    <div className="flex items-center gap-3 mb-6">
      <button
        onClick={() => navigate('/')}
        className="w-10 h-10 rounded-xl bg-white shadow-card flex items-center justify-center hover:bg-gray-50 transition-colors"
      >
        <ArrowLeft size={20} className="text-text-primary" />
      </button>
      <h1 className="text-xl font-semibold text-text-primary">{title}</h1>
    </div>
  );
}
