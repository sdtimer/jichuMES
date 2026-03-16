<template>
  <div class="kpi-card" :class="{ clickable: !!route }" @click="handleClick">
    <div class="kpi-icon" :style="{ background: iconBg, color: iconColor }">
      <el-icon :size="22"><component :is="icon" /></el-icon>
    </div>
    <div class="kpi-body">
      <div class="kpi-label">{{ label }}</div>
      <div class="kpi-value" :style="valueStyle || {}">
        <span v-if="loading" class="kpi-skeleton" />
        <template v-else>{{ formattedValue }}</template>
      </div>
      <div class="kpi-sub" v-if="sub">{{ sub }}</div>
    </div>
    <div class="kpi-trend" v-if="trend" :class="trendDir">
      <el-icon :size="14"><component :is="trendDir === 'up' ? 'Top' : 'Bottom'" /></el-icon>
      {{ trend }}
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { Top, Bottom } from '@element-plus/icons-vue'

const props = defineProps({
  label: { type: String, required: true },
  value: { type: [String, Number], default: '—' },
  sub: { type: String, default: '' },
  icon: { type: [String, Object], default: 'Document' },
  iconBg: { type: String, default: '#EFF6FF' },
  iconColor: { type: String, default: '#3B82F6' },
  trend: { type: String, default: '' },
  trendDir: { type: String, default: 'up' }, // 'up' | 'down'
  route: { type: String, default: '' },
  loading: { type: Boolean, default: false },
  valueStyle: { type: Object, default: null },
  format: { type: String, default: '' } // 'number' | 'percent' | ''
})

const router = useRouter()

const formattedValue = computed(() => {
  if (props.format === 'number' && typeof props.value === 'number') {
    return props.value.toLocaleString()
  }
  if (props.format === 'percent') {
    return `${props.value}%`
  }
  return props.value
})

function handleClick() {
  if (props.route) {
    router.push(props.route)
  }
}
</script>

<style scoped lang="scss">
.kpi-card {
  display: flex;
  align-items: flex-start;
  gap: 14px;
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  padding: 20px;
  transition: all 0.2s ease;
  height: 100%;
  position: relative;

  &.clickable {
    cursor: pointer;
  }
  &:hover {
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
    border-color: #CBD5E1;
    transform: translateY(-1px);
  }
}

.kpi-icon {
  width: 44px;
  height: 44px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.kpi-body {
  flex: 1;
  min-width: 0;
}

.kpi-label {
  font-size: 13px;
  color: #64748B;
  margin-bottom: 6px;
  font-weight: 500;
}

.kpi-value {
  font-size: 26px;
  font-weight: 700;
  color: #1E293B;
  line-height: 1.2;
  letter-spacing: -0.02em;
}

.kpi-sub {
  font-size: 12px;
  color: #94A3B8;
  margin-top: 4px;
}

.kpi-trend {
  position: absolute;
  top: 16px;
  right: 16px;
  font-size: 12px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 2px;
  padding: 2px 8px;
  border-radius: 20px;

  &.up {
    color: #16A34A;
    background: #F0FDF4;
  }
  &.down {
    color: #DC2626;
    background: #FEF2F2;
  }
}

.kpi-skeleton {
  display: inline-block;
  width: 60px;
  height: 28px;
  border-radius: 6px;
  background: linear-gradient(90deg, #F1F5F9 25%, #E2E8F0 50%, #F1F5F9 75%);
  background-size: 200% 100%;
  animation: shimmer 1.5s infinite;
}

@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}
</style>
