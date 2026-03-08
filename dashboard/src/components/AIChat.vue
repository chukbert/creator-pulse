<template>
  <div class="ai-chat">
    <!-- Messages Area -->
    <div ref="messagesEl" class="messages-area">
      <!-- Welcome Message -->
      <div v-if="store.chatMessages.length === 0" class="welcome-msg">
        <div class="welcome-icon">
          <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="var(--color-accent)" stroke-width="1.5">
            <path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" />
          </svg>
        </div>
        <h3>Ask anything about your sales</h3>
        <p>I can query your database and show you charts and insights.</p>
        <div class="suggested-chips">
          <button v-for="q in suggestedQuestions" :key="q" @click="askSuggested(q)" class="chip">
            {{ q }}
          </button>
        </div>
      </div>

      <!-- Chat Messages -->
      <template v-for="(msg, idx) in store.chatMessages" :key="idx">
        <!-- User Message -->
        <div v-if="msg.role === 'user'" class="msg msg-user">
          <div class="msg-bubble user-bubble">
            <p>{{ msg.content }}</p>
          </div>
        </div>

        <!-- Assistant Message -->
        <div v-else class="msg msg-assistant">
          <div class="msg-avatar">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="white" stroke-width="2">
              <path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" />
            </svg>
          </div>
          <div class="msg-content">
            <div class="msg-bubble assistant-bubble">
              <p class="msg-text">{{ msg.content }}</p>
              <span v-if="msg.cached" class="cached-badge">⚡ Cached</span>
            </div>
            <!-- Dynamic Chart -->
            <div v-if="msg.chartData" class="chart-wrap">
              <DynamicChart
                :chart-type="msg.chartData.chartType"
                :columns="msg.chartData.columns"
                :rows="msg.chartData.rows"
              />
            </div>
            <!-- SQL Preview -->
            <details v-if="msg.sql" class="sql-details">
              <summary>View SQL</summary>
              <code class="sql-code">{{ msg.sql }}</code>
            </details>
          </div>
        </div>
      </template>

      <!-- Typing Indicator -->
      <div v-if="store.loadingChat" class="msg msg-assistant">
        <div class="msg-avatar">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="white" stroke-width="2">
            <path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" />
          </svg>
        </div>
        <div class="msg-content">
          <div class="msg-bubble assistant-bubble typing">
            <span class="dot"></span>
            <span class="dot"></span>
            <span class="dot"></span>
          </div>
        </div>
      </div>
    </div>

    <!-- Input Area -->
    <div class="input-area">
      <input
        ref="inputEl"
        v-model="question"
        @keyup.enter="sendQuery"
        type="text"
        placeholder="Ask about your sales data…"
        class="input chat-input"
        :disabled="store.loadingChat"
      />
      <button
        @click="sendQuery"
        :disabled="store.loadingChat || !question.trim()"
        class="btn btn-primary send-btn"
      >
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <line x1="22" y1="2" x2="11" y2="13" />
          <polygon points="22 2 15 22 11 13 2 9 22 2" />
        </svg>
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, nextTick, watch } from 'vue'
import DynamicChart from './DynamicChart.vue'
import { useDashboardStore } from '../stores/dashboard'

const store = useDashboardStore()
const question = ref('')
const messagesEl = ref<HTMLElement>()
const inputEl = ref<HTMLInputElement>()

const suggestedQuestions = [
  'How much revenue this month?',
  'Top selling products',
  'Sales by product type',
  'Revenue trend last week'
]

function askSuggested(q: string) {
  question.value = q
  sendQuery()
}

async function sendQuery() {
  if (!question.value.trim() || store.loadingChat) return
  const q = question.value
  question.value = ''
  await store.sendAIQuery(q)
  scrollToBottom()
}

function scrollToBottom() {
  nextTick(() => {
    if (messagesEl.value) {
      messagesEl.value.scrollTop = messagesEl.value.scrollHeight
    }
  })
}

watch(() => store.chatMessages.length, () => {
  scrollToBottom()
})
</script>

<style scoped>
.ai-chat {
  display: flex;
  flex-direction: column;
  height: 100%;
}

.messages-area {
  flex: 1;
  overflow-y: auto;
  padding: 1.25rem;
}

/* Welcome */
.welcome-msg {
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  padding: 2rem 1rem;
}

.welcome-icon {
  width: 56px;
  height: 56px;
  background: var(--color-accent-light);
  border-radius: var(--radius-lg);
  display: flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 1rem;
}

.welcome-msg h3 {
  font-size: 1rem;
  font-weight: 700;
  color: var(--color-text-primary);
}

.welcome-msg p {
  font-size: 0.8125rem;
  color: var(--color-text-muted);
  margin-top: 0.25rem;
}

.suggested-chips {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
  margin-top: 1.25rem;
  justify-content: center;
}

.chip {
  padding: 0.375rem 0.875rem;
  font-size: 0.75rem;
  font-weight: 500;
  border: 1px solid var(--color-border);
  border-radius: var(--radius-full);
  background: var(--color-bg-card);
  color: var(--color-text-secondary);
  cursor: pointer;
  transition: all var(--transition-fast);
  font-family: inherit;
}

.chip:hover {
  border-color: var(--color-accent);
  color: var(--color-accent);
  background: var(--color-accent-light);
}

/* Messages */
.msg {
  display: flex;
  gap: 0.75rem;
  margin-bottom: 1rem;
}

.msg-user {
  justify-content: flex-end;
}

.msg-bubble {
  padding: 0.75rem 1rem;
  border-radius: var(--radius-lg);
  font-size: 0.8125rem;
  line-height: 1.5;
  max-width: 85%;
}

.user-bubble {
  background: var(--color-accent-gradient);
  color: white;
  border-bottom-right-radius: var(--radius-sm);
}

.assistant-bubble {
  background: var(--color-bg-card-hover);
  color: var(--color-text-primary);
  border-bottom-left-radius: var(--radius-sm);
}

.msg-avatar {
  width: 28px;
  height: 28px;
  background: var(--color-accent-gradient);
  border-radius: var(--radius-full);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  margin-top: 2px;
}

.msg-content {
  flex: 1;
  min-width: 0;
}

.msg-text {
  white-space: pre-wrap;
  word-break: break-word;
}

.cached-badge {
  display: inline-block;
  margin-top: 0.375rem;
  font-size: 0.6875rem;
  color: var(--color-success);
  font-weight: 500;
}

.chart-wrap {
  margin-top: 0.75rem;
  background: var(--color-bg-card);
  border: 1px solid var(--color-border-light);
  border-radius: var(--radius-md);
  padding: 1rem;
  min-height: 200px;
  overflow: hidden;
}

.sql-details {
  margin-top: 0.5rem;
}

.sql-details summary {
  font-size: 0.6875rem;
  color: var(--color-text-muted);
  cursor: pointer;
  user-select: none;
}

.sql-code {
  display: block;
  margin-top: 0.375rem;
  padding: 0.75rem;
  background: var(--color-bg-primary);
  color: var(--color-success);
  border-radius: var(--radius-sm);
  font-size: 0.75rem;
  font-family: 'Fira Code', monospace;
  overflow-x: auto;
  white-space: pre-wrap;
  word-break: break-all;
}

/* Typing Indicator */
.typing {
  display: flex;
  gap: 0.25rem;
  padding: 0.875rem 1.25rem;
}

.dot {
  width: 7px;
  height: 7px;
  background: var(--color-text-muted);
  border-radius: 50%;
  animation: typing-bounce 1.4s ease-in-out infinite;
}

.dot:nth-child(2) { animation-delay: 0.2s; }
.dot:nth-child(3) { animation-delay: 0.4s; }

@keyframes typing-bounce {
  0%, 60%, 100% { transform: translateY(0); }
  30% { transform: translateY(-6px); }
}

/* Input Area */
.input-area {
  padding: 1rem 1.25rem;
  border-top: 1px solid var(--color-border-light);
  display: flex;
  gap: 0.5rem;
}

.chat-input {
  flex: 1;
}

.send-btn {
  padding: 0.625rem;
  flex-shrink: 0;
}
</style>
