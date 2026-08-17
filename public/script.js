const inputForm = document.getElementById('input-form');
const userInput = document.getElementById('user-input');
const chatContainer = document.getElementById('chat-container');
const modelSelect = document.getElementById('model-select');
const clearBtn = document.getElementById('clear-btn');
const welcomeMessage = document.getElementById('welcome-message');
const sendBtn = document.getElementById('send-btn');

let messageHistory = [];

// Clear welcome message on first message
function hideWelcomeMessage() {
    if (welcomeMessage) {
        welcomeMessage.style.display = 'none';
    }
}

// Add message to DOM
function appendMessage(role, content) {
    hideWelcomeMessage();
    
    const messageDiv = document.createElement('div');
    messageDiv.classList.add('message', role);
    messageDiv.textContent = content;
    
    chatContainer.appendChild(messageDiv);
    chatContainer.scrollTop = chatContainer.scrollHeight;
    
    return messageDiv;
}

// Add typing indicator
function showTypingIndicator() {
    const indicatorDiv = document.createElement('div');
    indicatorDiv.classList.add('message', 'assistant', 'typing-container');
    
    const indicator = document.createElement('div');
    indicator.classList.add('typing-indicator');
    
    for (let i = 0; i < 3; i++) {
        const dot = document.createElement('div');
        dot.classList.add('typing-dot');
        indicator.appendChild(dot);
    }
    
    indicatorDiv.appendChild(indicator);
    chatContainer.appendChild(indicatorDiv);
    chatContainer.scrollTop = chatContainer.scrollHeight;
    
    return indicatorDiv;
}

// Submit message
inputForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    
    const text = userInput.value.trim();
    if (!text) return;
    
    userInput.value = '';
    userInput.disabled = true;
    sendBtn.disabled = true;
    
    // Add user message to UI and history
    appendMessage('user', text);
    messageHistory.push({ role: 'user', content: text });
    
    // Add typing indicator
    const typingIndicator = showTypingIndicator();
    
    try {
        const response = await fetch('/api/chat', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                model: modelSelect.value,
                messages: messageHistory
            })
        });
        
        // Remove typing indicator
        typingIndicator.remove();
        
        if (!response.ok) {
            const data = await response.json();
            throw new Error(data.error || 'Server error occurred');
        }
        
        const data = await response.json();
        const reply = data.message.content;
        
        // Add assistant message to UI and history
        appendMessage('assistant', reply);
        messageHistory.push({ role: 'assistant', content: reply });
        
    } catch (error) {
        typingIndicator.remove();
        appendMessage('system', `Error: ${error.message}`);
        // Remove the failed user message from history to maintain coherence
        messageHistory.pop();
    } finally {
        userInput.disabled = false;
        sendBtn.disabled = false;
        userInput.focus();
    }
});

// Clear button
clearBtn.addEventListener('click', () => {
    chatContainer.innerHTML = '';
    messageHistory = [];
    if (welcomeMessage) {
        welcomeMessage.style.display = 'flex';
    }
});
