/**
 * Boxing Coach App
 * A browser-based boxing workout generator and timer
 */

// ==================== CONSTANTS ====================

const PUNCH_NAMES = {
    1: 'Jab',
    2: 'Cross',
    3: 'Lead Hook',
    4: 'Rear Hook',
    5: 'Lead Uppercut',
    6: 'Rear Uppercut'
};

// Combination library organized by difficulty and purpose
const COMBINATIONS = {
    beginner: [
        // Basic fundamentals
        { combo: [1], name: 'Single Jab', focus: 'speed' },
        { combo: [1, 1], name: 'Double Jab', focus: 'speed' },
        { combo: [1, 2], name: 'Jab-Cross', focus: 'power' },
        { combo: [1, 1, 2], name: 'Double Jab-Cross', focus: 'setup' },
        { combo: [2], name: 'Single Cross', focus: 'power' },
        { combo: [1, 2, 1], name: 'Jab-Cross-Jab', focus: 'speed' },
    ],
    intermediate: [
        // Adding hooks
        { combo: [1, 2, 3], name: 'Jab-Cross-Hook', focus: 'power' },
        { combo: [1, 2, 1, 2], name: 'Four Straight', focus: 'endurance' },
        { combo: [3, 2], name: 'Hook-Cross', focus: 'power' },
        { combo: [1, 2, 3, 2], name: 'Classic Four', focus: 'combination' },
        { combo: [1, 3], name: 'Jab-Hook', focus: 'angle' },
        { combo: [2, 3, 2], name: 'Cross-Hook-Cross', focus: 'power' },
        { combo: [1, 1, 2, 3], name: 'Double Jab-Cross-Hook', focus: 'setup' },
        { combo: [4, 3], name: 'Rear Hook-Lead Hook', focus: 'power' },
        { combo: [1, 2, 3, 4], name: 'Straight-Hooks', focus: 'combination' },
    ],
    advanced: [
        // Full arsenal with uppercuts
        { combo: [1, 2, 5, 2], name: 'Jab-Cross-Upper-Cross', focus: 'body' },
        { combo: [1, 6, 3, 2], name: 'Jab-Upper-Hook-Cross', focus: 'inside' },
        { combo: [3, 6, 3, 2], name: 'Hook-Upper-Hook-Cross', focus: 'inside' },
        { combo: [5, 6, 3, 2], name: 'Double Upper-Hook-Cross', focus: 'body' },
        { combo: [1, 2, 3, 4, 2], name: 'Five Piece', focus: 'combination' },
        { combo: [1, 2, 5, 4, 2], name: 'Mixed Five', focus: 'advanced' },
        { combo: [1, 1, 2, 3, 2], name: 'Setup Five', focus: 'technical' },
        { combo: [2, 3, 2, 3, 2], name: 'Power Chain', focus: 'power' },
        { combo: [1, 2, 1, 6, 3, 2], name: 'Six Piece', focus: 'advanced' },
        { combo: [5, 2, 3, 6, 3, 2], name: 'Body to Head', focus: 'levels' },
    ]
};

// Rest periods in seconds by intensity
const REST_PERIODS = {
    beginner: 90,      // 1:30
    intermediate: 60,  // 1:00
    advanced: 45       // 0:45
};

// Combo duration in seconds (how long to repeat each combo)
const COMBO_DURATION = 30;

// Round duration in seconds
const ROUND_DURATION = 180; // 3 minutes

// Get ready countdown
const GET_READY_DURATION = 10;

// ==================== STATE ====================

const state = {
    duration: 30,           // Total workout duration in minutes
    intensity: 'intermediate',
    rounds: 8,
    workout: null,          // Generated workout
    currentRound: 0,
    currentComboIndex: 0,
    isResting: false,
    isPaused: false,
    isRunning: false,
    timeRemaining: 0,
    totalElapsed: 0,
    totalWorkoutTime: 0,
    comboTimeRemaining: 0,
    phase: 'setup',         // setup, getReady, round, rest, complete
    timerInterval: null,
    audioContext: null
};

// ==================== AUDIO ====================

function initAudio() {
    if (state.audioContext) return;
    state.audioContext = new (window.AudioContext || window.webkitAudioContext)();
}

function playTone(frequency, duration, type = 'sine') {
    if (!state.audioContext) initAudio();

    const oscillator = state.audioContext.createOscillator();
    const gainNode = state.audioContext.createGain();

    oscillator.connect(gainNode);
    gainNode.connect(state.audioContext.destination);

    oscillator.frequency.value = frequency;
    oscillator.type = type;

    gainNode.gain.setValueAtTime(0.3, state.audioContext.currentTime);
    gainNode.gain.exponentialRampToValueAtTime(0.01, state.audioContext.currentTime + duration);

    oscillator.start(state.audioContext.currentTime);
    oscillator.stop(state.audioContext.currentTime + duration);
}

function playRoundStart() {
    // Triple beep - high energy
    playTone(880, 0.15);
    setTimeout(() => playTone(880, 0.15), 200);
    setTimeout(() => playTone(1100, 0.3), 400);
}

function playRoundEnd() {
    // Double low beep
    playTone(440, 0.2);
    setTimeout(() => playTone(330, 0.4), 250);
}

function playComboChange() {
    // Quick chirp
    playTone(660, 0.1);
}

function playCountdown() {
    // Single beep
    playTone(550, 0.1);
}

function playWorkoutComplete() {
    // Victory fanfare
    playTone(523, 0.2);
    setTimeout(() => playTone(659, 0.2), 200);
    setTimeout(() => playTone(784, 0.2), 400);
    setTimeout(() => playTone(1047, 0.4), 600);
}

// ==================== WORKOUT GENERATION ====================

function generateWorkout() {
    const { duration, intensity } = state;

    // Calculate number of rounds based on duration
    const restPeriod = REST_PERIODS[intensity];
    const roundWithRest = ROUND_DURATION + restPeriod;
    // Subtract one rest period since last round doesn't need rest after
    const totalRounds = Math.floor((duration * 60 + restPeriod) / roundWithRest);

    state.rounds = Math.max(1, totalRounds);
    state.totalWorkoutTime = (state.rounds * ROUND_DURATION) + ((state.rounds - 1) * restPeriod);

    // Generate rounds
    const workout = [];
    const combosPerRound = Math.floor(ROUND_DURATION / COMBO_DURATION);

    // Get available combinations based on intensity
    let availableCombos = [...COMBINATIONS.beginner];
    if (intensity === 'intermediate' || intensity === 'advanced') {
        availableCombos = [...availableCombos, ...COMBINATIONS.intermediate];
    }
    if (intensity === 'advanced') {
        availableCombos = [...availableCombos, ...COMBINATIONS.advanced];
    }

    for (let round = 0; round < state.rounds; round++) {
        const roundCombos = [];
        const usedIndices = new Set();

        // Progressive difficulty within workout
        const roundProgress = round / state.rounds;

        for (let i = 0; i < combosPerRound; i++) {
            // Bias toward harder combos as workout progresses
            let comboPool = availableCombos;

            if (roundProgress > 0.7 && intensity !== 'beginner') {
                // Last 30% of workout - favor harder combos
                const hardCombos = [...COMBINATIONS.intermediate];
                if (intensity === 'advanced') {
                    hardCombos.push(...COMBINATIONS.advanced);
                }
                if (hardCombos.length > 0) {
                    comboPool = Math.random() > 0.3 ? hardCombos : availableCombos;
                }
            }

            // Pick a combo we haven't used this round
            let attempts = 0;
            let comboIndex;
            do {
                comboIndex = Math.floor(Math.random() * comboPool.length);
                attempts++;
            } while (usedIndices.has(comboIndex) && attempts < 20);

            usedIndices.add(comboIndex);
            roundCombos.push({
                ...comboPool[comboIndex],
                duration: COMBO_DURATION
            });
        }

        workout.push({
            roundNumber: round + 1,
            combos: roundCombos,
            restAfter: round < state.rounds - 1 ? restPeriod : 0
        });
    }

    state.workout = workout;
    return workout;
}

// ==================== UI UPDATES ====================

function showScreen(screenId) {
    document.querySelectorAll('.screen').forEach(screen => {
        screen.classList.remove('active');
    });
    document.getElementById(screenId).classList.add('active');
}

function updatePreview() {
    const restPeriod = REST_PERIODS[state.intensity];
    const roundWithRest = ROUND_DURATION + restPeriod;
    const totalRounds = Math.floor((state.duration * 60 + restPeriod) / roundWithRest);

    document.getElementById('preview-rounds').textContent = Math.max(1, totalRounds);
    document.getElementById('preview-rest').textContent = formatTime(restPeriod);
}

function formatTime(seconds) {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins}:${secs.toString().padStart(2, '0')}`;
}

function updateTimerDisplay() {
    const timerDisplay = document.getElementById('timer-display');
    const timerLabel = document.getElementById('timer-label');
    const progressRing = document.getElementById('progress-ring');
    const circumference = 2 * Math.PI * 90; // radius = 90

    timerDisplay.textContent = formatTime(Math.ceil(state.timeRemaining));

    // Calculate progress
    let progress = 0;
    let maxTime = 0;

    switch (state.phase) {
        case 'getReady':
            maxTime = GET_READY_DURATION;
            timerLabel.textContent = 'GET READY';
            break;
        case 'round':
            maxTime = ROUND_DURATION;
            timerLabel.textContent = 'ROUND';
            break;
        case 'rest':
            maxTime = REST_PERIODS[state.intensity];
            timerLabel.textContent = 'REST';
            break;
    }

    if (maxTime > 0) {
        progress = state.timeRemaining / maxTime;
    }

    const dashOffset = circumference * (1 - progress);
    progressRing.style.strokeDashoffset = dashOffset;

    // Update phase styling
    const workoutContainer = document.querySelector('.workout-container');
    workoutContainer.classList.remove('phase-round', 'phase-rest', 'phase-warmup', 'phase-cooldown');
    if (state.phase === 'getReady') {
        workoutContainer.classList.add('phase-warmup');
    } else if (state.phase === 'rest') {
        workoutContainer.classList.add('phase-rest');
    } else {
        workoutContainer.classList.add('phase-round');
    }
}

function updateRoundDisplay() {
    const roundDisplay = document.getElementById('round-display');
    const currentPhase = document.getElementById('current-phase');

    if (state.phase === 'getReady') {
        currentPhase.textContent = 'GET READY';
        roundDisplay.textContent = `Round 1 Starting`;
    } else if (state.phase === 'rest') {
        currentPhase.textContent = 'REST';
        roundDisplay.textContent = `After Round ${state.currentRound + 1}`;
    } else {
        currentPhase.textContent = 'ROUND';
        roundDisplay.textContent = `${state.currentRound + 1} / ${state.rounds}`;
    }
}

function updateComboDisplay() {
    const comboSection = document.getElementById('combo-section');
    const restSection = document.getElementById('rest-section');
    const comboDisplay = document.getElementById('combo-display');
    const comboNames = document.getElementById('combo-names');
    const comboInstruction = document.getElementById('combo-instruction');

    if (state.phase === 'rest' || state.phase === 'getReady') {
        comboSection.classList.add('hidden');
        restSection.classList.remove('hidden');

        // Show next combo preview
        const nextCombo = document.getElementById('next-combo');
        if (state.workout && state.workout[state.currentRound]) {
            const nextRound = state.phase === 'rest' ? state.currentRound + 1 : state.currentRound;
            if (state.workout[nextRound] && state.workout[nextRound].combos[0]) {
                nextCombo.textContent = state.workout[nextRound].combos[0].combo.join('-');
            }
        }
        return;
    }

    comboSection.classList.remove('hidden');
    restSection.classList.add('hidden');

    if (!state.workout || !state.workout[state.currentRound]) return;

    const currentCombo = state.workout[state.currentRound].combos[state.currentComboIndex];
    if (!currentCombo) return;

    // Update punch display
    comboDisplay.innerHTML = currentCombo.combo
        .map(punch => `<span class="combo-punch">${punch}</span>`)
        .join('');

    // Update names
    comboNames.textContent = currentCombo.combo
        .map(punch => PUNCH_NAMES[punch])
        .join(' - ');

    // Update instruction
    const timeLeft = Math.ceil(state.comboTimeRemaining);
    comboInstruction.textContent = `${timeLeft}s remaining`;
}

function updateProgressBar() {
    const progressFill = document.getElementById('workout-progress');
    const elapsedTime = document.getElementById('elapsed-time');
    const totalTime = document.getElementById('total-time');

    const progress = (state.totalElapsed / state.totalWorkoutTime) * 100;
    progressFill.style.width = `${Math.min(100, progress)}%`;

    elapsedTime.textContent = formatTime(Math.floor(state.totalElapsed));
    totalTime.textContent = `/ ${formatTime(state.totalWorkoutTime)}`;
}

function updatePauseButton() {
    const pauseBtn = document.getElementById('pause-btn');
    const pauseIcon = pauseBtn.querySelector('.pause-icon');
    const playIcon = pauseBtn.querySelector('.play-icon');

    if (state.isPaused) {
        pauseIcon.classList.add('hidden');
        playIcon.classList.remove('hidden');
    } else {
        pauseIcon.classList.remove('hidden');
        playIcon.classList.add('hidden');
    }
}

// ==================== WORKOUT FLOW ====================

function startWorkout() {
    initAudio();
    generateWorkout();

    state.currentRound = 0;
    state.currentComboIndex = 0;
    state.totalElapsed = 0;
    state.isRunning = true;
    state.isPaused = false;
    state.phase = 'getReady';
    state.timeRemaining = GET_READY_DURATION;

    showScreen('workout-screen');
    updateRoundDisplay();
    updateTimerDisplay();
    updateComboDisplay();
    updateProgressBar();

    startTimer();
}

function startTimer() {
    if (state.timerInterval) {
        clearInterval(state.timerInterval);
    }

    let lastTime = Date.now();

    state.timerInterval = setInterval(() => {
        if (state.isPaused || !state.isRunning) return;

        const now = Date.now();
        const delta = (now - lastTime) / 1000;
        lastTime = now;

        state.timeRemaining -= delta;

        if (state.phase !== 'getReady' && state.phase !== 'rest') {
            state.totalElapsed += delta;
            state.comboTimeRemaining -= delta;
        }

        // Countdown beeps
        if (state.timeRemaining <= 3 && state.timeRemaining > 0) {
            const secondsLeft = Math.ceil(state.timeRemaining);
            if (Math.abs(state.timeRemaining - secondsLeft) < 0.1) {
                playCountdown();
            }
        }

        // Check for combo change during round
        if (state.phase === 'round' && state.comboTimeRemaining <= 0) {
            nextCombo();
        }

        // Check for phase transition
        if (state.timeRemaining <= 0) {
            handlePhaseEnd();
        }

        updateTimerDisplay();
        updateComboDisplay();
        updateProgressBar();
    }, 100);
}

function nextCombo() {
    const round = state.workout[state.currentRound];
    state.currentComboIndex++;

    if (state.currentComboIndex >= round.combos.length) {
        state.currentComboIndex = 0; // Loop combos if round isn't over
    }

    state.comboTimeRemaining = COMBO_DURATION;
    playComboChange();
    updateComboDisplay();
}

function handlePhaseEnd() {
    switch (state.phase) {
        case 'getReady':
            // Start first round
            state.phase = 'round';
            state.timeRemaining = ROUND_DURATION;
            state.comboTimeRemaining = COMBO_DURATION;
            state.currentComboIndex = 0;
            playRoundStart();
            break;

        case 'round':
            // End of round
            playRoundEnd();

            if (state.currentRound >= state.rounds - 1) {
                // Workout complete
                completeWorkout();
                return;
            }

            // Start rest period
            state.phase = 'rest';
            state.timeRemaining = REST_PERIODS[state.intensity];
            break;

        case 'rest':
            // Start next round
            state.currentRound++;
            state.currentComboIndex = 0;
            state.phase = 'round';
            state.timeRemaining = ROUND_DURATION;
            state.comboTimeRemaining = COMBO_DURATION;
            playRoundStart();
            break;
    }

    updateRoundDisplay();
    updateComboDisplay();
}

function togglePause() {
    state.isPaused = !state.isPaused;
    updatePauseButton();
}

function quitWorkout() {
    if (confirm('Are you sure you want to quit?')) {
        stopWorkout();
        showScreen('setup-screen');
    }
}

function stopWorkout() {
    state.isRunning = false;
    state.isPaused = false;
    state.phase = 'setup';

    if (state.timerInterval) {
        clearInterval(state.timerInterval);
        state.timerInterval = null;
    }
}

function completeWorkout() {
    stopWorkout();
    playWorkoutComplete();

    // Update completion stats
    document.getElementById('final-rounds').textContent = state.rounds;
    document.getElementById('final-time').textContent = formatTime(Math.floor(state.totalElapsed));

    // Count total combos
    let totalCombos = 0;
    state.workout.forEach(round => {
        totalCombos += round.combos.length;
    });
    document.getElementById('final-combos').textContent = totalCombos;

    showScreen('complete-screen');
}

// ==================== EVENT LISTENERS ====================

function initEventListeners() {
    // Duration buttons
    document.querySelectorAll('.duration-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.duration-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            state.duration = parseInt(btn.dataset.duration);
            updatePreview();
        });
    });

    // Intensity buttons
    document.querySelectorAll('.intensity-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.intensity-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            state.intensity = btn.dataset.intensity;
            updatePreview();
        });
    });

    // Start workout button
    document.getElementById('start-workout-btn').addEventListener('click', startWorkout);

    // Pause button
    document.getElementById('pause-btn').addEventListener('click', togglePause);

    // Quit button
    document.getElementById('quit-btn').addEventListener('click', quitWorkout);

    // New workout button
    document.getElementById('new-workout-btn').addEventListener('click', () => {
        showScreen('setup-screen');
    });

    // Prevent screen sleep on mobile (where supported)
    if ('wakeLock' in navigator) {
        document.getElementById('start-workout-btn').addEventListener('click', async () => {
            try {
                await navigator.wakeLock.request('screen');
            } catch (err) {
                console.log('Wake lock not available');
            }
        });
    }
}

// ==================== INITIALIZATION ====================

document.addEventListener('DOMContentLoaded', () => {
    initEventListeners();
    updatePreview();
});
