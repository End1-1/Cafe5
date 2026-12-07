<script setup>
import { formatPrice } from '../api'
import { useLazyMount } from '../composables/useLazyMount'

defineProps({
  dishes: { type: Array, default: () => [] },
})
defineEmits(['open'])

const { el, visible } = useLazyMount()
</script>

<template>
  <div ref="el" class="dish-list">
    <template v-if="visible">
      <button
        v-for="dish in dishes"
        :key="dish.f_id"
        type="button"
        class="dish-list__row"
        :class="{ stoplist: Number(dish.f_stoplist) >= 0 }"
        @click="$emit('open', dish)"
      >
        <span class="dish-list__name">{{ dish.f_name }}</span>
        <span class="dish-list__dots" aria-hidden="true" />
        <span class="price dish-list__price">{{ formatPrice(dish.f_price) }}</span>
      </button>
    </template>
    <div v-else class="h-12 bg-white/5" />
  </div>
</template>

<style scoped>
.dish-list {
  display: flex;
  flex-direction: column;
  gap: 0;
}

.dish-list__row {
  width: 100%;
  display: flex;
  align-items: baseline;
  gap: 6px;
  padding: 2px 0;
  text-align: left;
  background: transparent;
  border: 0;
  color: inherit;
  cursor: pointer;
}

.dish-list__name {
  flex: 0 1 auto;
  min-width: 0;
  max-width: 72%;
  font-size: 13px;
  line-height: 1.2;
  color: #fff;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.dish-list__dots {
  flex: 1 1 auto;
  min-width: 12px;
  border-bottom: 1px dotted rgba(255, 255, 255, 0.28);
  transform: translateY(-2px);
}

.dish-list__price {
  flex: 0 0 auto;
  font-size: 13px;
  line-height: 1.2;
}
</style>
