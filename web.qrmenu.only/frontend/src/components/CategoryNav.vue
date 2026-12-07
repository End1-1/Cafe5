<script setup>
defineProps({
  sections: { type: Array, default: () => [] },
  activeId: { type: [Number, String], default: null },
})
defineEmits(['select'])
</script>

<template>
  <div class="sticky top-0 z-20 -mx-2.5 px-2.5 py-2 backdrop-blur-md bg-black/55 border-b border-white/10">
    <div class="flex gap-2 overflow-x-auto no-scrollbar">
      <button
        v-for="s in sections"
        :key="s.f_id"
        type="button"
        class="cat-chip"
        :class="{ active: Number(activeId) === Number(s.f_id) }"
        @click="$emit('select', s.f_id)"
      >
        {{ s.f_name || '—' }}
      </button>
    </div>
  </div>
</template>

<style scoped>
.no-scrollbar::-webkit-scrollbar {
  display: none;
}
.no-scrollbar {
  scrollbar-width: none;
}
</style>
