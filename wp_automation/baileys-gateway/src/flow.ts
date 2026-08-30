import type { WASocket } from '@whiskeysockets/baileys';

// Configurable n8n Webhook URL for the Hotel AI Assistant
const N8N_AI_WEBHOOK_URL = process.env.N8N_AI_WEBHOOK_URL || 'http://localhost:5678/webhook/hotel/voice-query';
const HOTEL_NAME = process.env.HOTEL_NAME || 'Azure Stay';

// In-memory set of phone numbers where the AI bot is explicitly ACTIVE
// By default, the bot is OFF for all chats until a user sends /botstart
const activeBotChats = new Set<string>();

interface AiWebhookResponse {
  reply?: string;
  booking_confirmed?: boolean;
  end_call?: boolean;
}

/**
 * Normalizes input command string (removes leading slashes, extra spaces)
 */
function normalizeCommand(text: string): string {
  return text.trim().toLowerCase().replace(/[\s_\-]+/g, '');
}

/**
 * Main Inbound Message Handler for Azure Stay Hotel WhatsApp Assistant
 * Features per-chat toggle activation: /botstart (ON) and /botoff (OFF)
 */
export async function handleInbound(
  sock: WASocket,
  jid: string,
  body: string,
  phone: string,
  pushName?: string
): Promise<void> {
  const guestName = pushName || `Guest ${phone.slice(-4)}`;
  const messageText = body.trim();
  const normalized = normalizeCommand(messageText);

  if (!messageText) return;

  // ── 1. ACTIVATION COMMAND: /botstart ──────────────────────────────────────
  if (
    normalized === '/botstart' ||
    normalized === 'botstart' ||
    normalized === '/start' ||
    normalized === 'bot/start' ||
    normalized === '/boton' ||
    normalized === 'boton'
  ) {
    activeBotChats.add(phone);
    console.log(`[Hotel WhatsApp 🟢] AI Bot ACTIVATED for ${guestName} (+${phone})`);

    const activationMsg = 
      `🏨 *Welcome to Azure Stay, ${guestName}!* 🌟\n\n` +
      `I am your AI Concierge and I am now *ACTIVE* for this chat.\n\n` +
      `I can assist you with:\n` +
      `• Live room availability & pricing\n` +
      `• Hotel amenities & property policies\n` +
      `• Instant reservation & email confirmation\n\n` +
      `_Type */botoff* anytime to turn off AI assistance._\n\n` +
      `How may I assist you with your booking today?`;

    await sock.sendMessage(jid, { text: activationMsg });
    return;
  }

  // ── 2. DEACTIVATION COMMAND: /botoff ──────────────────────────────────────
  if (
    normalized === '/botoff' ||
    normalized === 'botoff' ||
    normalized === '/stop' ||
    normalized === 'bot/off' ||
    normalized === '/botpause'
  ) {
    activeBotChats.delete(phone);
    console.log(`[Hotel WhatsApp 🔴] AI Bot DEACTIVATED for ${guestName} (+${phone})`);

    const deactivationMsg = 
      `⏸️ *Azure Stay AI Assistant has been turned OFF for this chat.*\n\n` +
      `Our human front desk team will attend to any messages here.\n\n` +
      `_Type */botstart* anytime if you want to turn the AI back on._`;

    await sock.sendMessage(jid, { text: deactivationMsg });
    return;
  }

  // ── 3. IF BOT IS OFF FOR THIS USER → STAY COMPLETELY SILENT ──────────────
  if (!activeBotChats.has(phone)) {
    console.log(`[Hotel WhatsApp 🤫] Bot is OFF for ${guestName} (+${phone}). Ignoring message: "${messageText}"`);
    return;
  }

  // ── 4. BOT IS ACTIVE: Forward to Hotel AI Assistant in n8n ────────────────
  console.log(`[Hotel WhatsApp 📥] Processing active chat from ${guestName} (+${phone}): "${messageText}"`);

  // Show typing presence in WhatsApp
  try {
    await sock.sendPresenceUpdate('composing', jid);
  } catch (err) {
    // Non-blocking
  }

  try {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 25000); // 25s timeout

    const payload = {
      call_id: `wa_${phone}_${Date.now()}`,
      caller_phone: `+${phone}`,
      caller_name: guestName,
      query: messageText,
      channel: 'whatsapp_baileys',
    };

    let response = await fetch(N8N_AI_WEBHOOK_URL, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
      signal: controller.signal,
    });

    // If production webhook returns 404 (e.g. workflow is unpublished/in test mode), try test webhook URL
    if (response.status === 404 && N8N_AI_WEBHOOK_URL.includes('/webhook/')) {
      const testUrl = N8N_AI_WEBHOOK_URL.replace('/webhook/', '/webhook-test/');
      console.log(`[Hotel AI 🔄] Production webhook returned 404, trying test webhook: ${testUrl}`);
      response = await fetch(testUrl, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
        signal: controller.signal,
      });
    }

    clearTimeout(timeoutId);

    if (!response.ok) {
      throw new Error(`n8n webhook returned status ${response.status} (Please click 'Publish' in n8n)`);
    }

    const rawBody = await response.text();
    let data: AiWebhookResponse = {};

    if (rawBody && rawBody.trim()) {
      try {
        data = JSON.parse(rawBody);
      } catch (parseErr) {
        data = { reply: rawBody.trim() };
      }
    }

    const replyText = data.reply || (typeof data === 'string' ? data : '');

    if (replyText) {
      console.log(`[Hotel WhatsApp 📤] AI Reply to ${guestName}: "${replyText}"`);
      await sock.sendMessage(jid, { text: replyText });
    } else if (data.booking_confirmed) {
      console.log(`[Hotel WhatsApp 🎉] Booking confirmed for ${guestName} (+${phone})!`);
      const confirmReply = `🎉 *Aapki booking successfully confirm ho gayi hai!* Dhanyavaad ${guestName} ji. Confirmation details aapke record mein save kar li gayi hain.`;
      await sock.sendMessage(jid, { text: confirmReply });
    } else {
      const defaultReply = `Namaste ${guestName}! How may I help you with room bookings or rates at ${HOTEL_NAME}?`;
      await sock.sendMessage(jid, { text: defaultReply });
    }

  } catch (err: any) {
    console.error(`[Hotel AI ⚠️ Error]:`, err.message || err);

    const fallbackMessage = 
      `Hello ${guestName}! Thank you for contacting Azure Stay.\n\n` +
      `Our reservation desk has received your request and our front office team will assist you shortly.\n` +
      `For immediate reservations, please call our front desk directly at +91 22 4000 1122.`;

    try {
      await sock.sendMessage(jid, { text: fallbackMessage });
    } catch (sendErr) {
      console.error('[Hotel WhatsApp ❌] Failed to send fallback message:', sendErr);
    }
  } finally {
    try {
      await sock.sendPresenceUpdate('paused', jid);
    } catch {
      // Non-blocking
    }
  }
}
