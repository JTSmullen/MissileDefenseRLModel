#AI made the plotting stuff

import pandas as pd
import matplotlib.pyplot as plt

# Read the training log data
df = pd.read_csv('training_log.csv')

# Create a figure and a set of subplots
fig, ax1 = plt.subplots(figsize=(12, 6))

# Plot Reward on the first y-axis
color = 'tab:blue'
ax1.set_xlabel('Episode')
ax1.set_ylabel('Total Reward', color=color)
ax1.plot(df['Episode'], df['Reward'], color=color, alpha=0.6, label='Reward')
ax1.tick_params(axis='y', labelcolor=color)
ax1.set_title('Training Convergence')

# Create a second y-axis to plot Epsilon
ax2 = ax1.twinx()
color = 'tab:red'
ax2.set_ylabel('Epsilon', color=color)
ax2.plot(df['Episode'], df['Epsilon'], color=color, label='Epsilon')
ax2.tick_params(axis='y', labelcolor=color)

# Add a third y-axis for the Learning Rate
ax3 = ax1.twinx()
ax3.spines['right'].set_position(('outward', 60))
color = 'tab:green'
ax3.set_ylabel('Learning Rate', color=color)
ax3.plot(df['Episode'], df['LearningRate'], color=color, linestyle='--', label='Learning Rate')
ax3.tick_params(axis='y', labelcolor=color)


# Add legends
lines, labels = ax1.get_legend_handles_labels()
lines2, labels2 = ax2.get_legend_handles_labels()
lines3, labels3 = ax3.get_legend_handles_labels()
ax2.legend(lines + lines2 + lines3, labels + labels2 + labels3, loc='lower left')


fig.tight_layout()  # otherwise the right y-label is slightly clipped
plt.savefig('training_log.png')
plt.show()
