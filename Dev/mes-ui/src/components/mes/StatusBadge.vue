<template>
  <span class="status-badge" :class="[type, { pulse: pulse }]">
    <span class="status-dot" />
    <span class="status-text"><slot>{{ label }}</slot></span>
  </span>
</template>

<script setup>
defineProps({
  label: { type: String, default: '' },
  type: { type: String, default: 'default' }, // 'success' | 'warning' | 'danger' | 'info' | 'default'
  pulse: { type: Boolean, default: false }
})
</script>

<style scoped lang="scss">
.status-badge {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  font-weight: 500;
  padding: 4px 10px;
  border-radius: 20px;
  line-height: 1;
}

.status-dot {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  flex-shrink: 0;
}

// Color variants
.success {
  color: #16A34A;
  background: #F0FDF4;
  .status-dot { background: #16A34A; }
}

.warning {
  color: #D97706;
  background: #FFFBEB;
  .status-dot { background: #D97706; }
}

.danger {
  color: #DC2626;
  background: #FEF2F2;
  .status-dot { background: #DC2626; }
}

.info {
  color: #2563EB;
  background: #EFF6FF;
  .status-dot { background: #2563EB; }
}

.default {
  color: #64748B;
  background: #F1F5F9;
  .status-dot { background: #94A3B8; }
}

// Pulse animation for active/online status
.pulse .status-dot {
  position: relative;
  &::after {
    content: '';
    position: absolute;
    top: -3px;
    left: -3px;
    width: 13px;
    height: 13px;
    border-radius: 50%;
    background: inherit;
    opacity: 0.4;
    animation: pulse-ring 1.5s ease-out infinite;
  }
}

@keyframes pulse-ring {
  0% { transform: scale(0.8); opacity: 0.5; }
  100% { transform: scale(1.8); opacity: 0; }
}
</style>
