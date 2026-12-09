#!/bin/bash
# ClaimAR ML - Setup Script
# Ejecutar: bash setup.sh

set -e

echo "🚀 Configurando ClaimAR ML Environment..."

# 1. Verificar Python
python_version=$(python3 --version 2>&1 | cut -d' ' -f2)
echo "✅ Python: $python_version"

# 2. Crear venv si no existe
if [ ! -d ".venv" ]; then
    echo "📦 Creando virtual environment..."
    python3 -m venv .venv
fi

# 3. Activar venv
source .venv/bin/activate
echo "✅ Venv activado"

# 4. Actualizar pip
pip install --upgrade pip setuptools wheel -q

# 5. Instalar requirements
echo "📥 Instalando dependencias..."
pip install -r requirements.txt -q

# 6. Registrar kernel Jupyter
python -m ipykernel install --user --name=claimar-ml --display-name "ClaimAR ML" -q
echo "✅ Kernel Jupyter registrado: 'ClaimAR ML'"

# 7. Verificar estructura
echo ""
echo "📁 Estructura del proyecto:"
tree -L 3 -I '__pycache__|.venv|*.pyc' 2>/dev/null || find . -type f -name "*.py" -o -name "*.ipynb" -o -name "*.csv" -o -name "*.txt" -o -name "*.sh" | head -30 | sort

# 8. Test rápido rules_engine
echo ""
echo "🧪 Test rápido Rules Engine..."
python -c "
import sys
sys.path.insert(0, 'src')
from claimar_ml.rules_engine import CostRulesEngine
engine = CostRulesEngine()
result = engine.estimate(
    partes_dañadas=['paragolpes_delantero', 'faro_delantero_izq'],
    severidad_por_parte={'paragolpes_delantero': 'moderado', 'faro_delantero_izq': 'leve'},
    vehicle_info={'brand': 'toyota', 'model': 'corolla', 'year': 2022}
)
print(f'✅ Rules Engine OK - Costo: \${result.costo_total_usd:,.2f}, Tiempo: {result.tiempo_total_horas:.1f}h, Confianza: {result.confianza:.0%}')
"

echo ""
echo "✨ Setup completado!"
echo ""
echo "📋 Próximos pasos:"
echo "   1. jupyter notebook notebooks/01_explore_prices.ipynb"
echo "   2. jupyter notebook notebooks/02_explore_repair_orders.ipynb"
echo "   3. python src/claimar_ml/rules_engine.py  # test completo"
echo ""
echo "💡 Para activar el environment en nueva terminal:"
echo "   cd claimar-ml && source .venv/bin/activate"