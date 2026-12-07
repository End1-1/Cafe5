<script setup>
import DishCard from './DishCard.vue'

defineProps({
  dishes: { type: Array, default: () => [] },
})
defineEmits(['open'])
</script>

<template>
  <div class="grid grid-cols-3 gap-1.5">
    <DishCard
      v-for="dish in dishes"
      :key="dish.f_id"
      :dish="dish"
      @open="$emit('open', $event)"
    />
  </div>
</template>
