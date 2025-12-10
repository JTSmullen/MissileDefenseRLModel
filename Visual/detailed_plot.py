import pandas as pd
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D

# Configuration
INPUT_FILE = 'flight_data.csv'
OUTPUT_FILE = 'detailed_10_intercepts.png'

def main():
    # 1. Load Data
    try:
        df = pd.read_csv(INPUT_FILE)
        # Clean up string columns
        for col in ['Target_Type', 'Interceptor_Type', 'Hit_Status']:
            df[col] = df[col].astype(str).str.strip()
    except FileNotFoundError:
        print(f"Error: {INPUT_FILE} not found. Run the Ada simulation first!")
        exit()

    # 2. Setup Plot
    fig = plt.figure(figsize=(14, 10))
    ax = fig.add_subplot(111, projection='3d')

    # Color Mapping
    colors = {
        'BALLISTIC': 'crimson',
        'CRUISE':    'orange',
        'HYPERSONIC': 'purple'
    }

    # 3. Filter for exactly the first 10 episodes
    all_episodes = df['Episode'].unique()
    target_episodes = all_episodes[:10]
    
    print(f"Plotting details for Episodes: {target_episodes}")

    for ep in target_episodes:
        data = df[df['Episode'] == ep]
        
        # Meta info
        m_type = data['Target_Type'].iloc[0]
        hit = "HIT" in data['Hit_Status'].values
        
        # --- PLOTTING MISSILE (Target) ---
        # Dashed line, color-coded by type
        ax.plot(data['M_X'], data['M_Y'], data['M_Z'], 
                color=colors.get(m_type, 'gray'), 
                linestyle='--', 
                linewidth=1.5,
                alpha=0.7)
        
        # Missile Start Marker (Black 'X')
        ax.scatter(data['M_X'].iloc[0], data['M_Y'].iloc[0], data['M_Z'].iloc[0], 
                   c='black', marker='x', s=30, label='_nolegend_')

        # --- PLOTTING INTERCEPTOR ---
        # Solid blue line
        ax.plot(data['I_X'], data['I_Y'], data['I_Z'], 
                color='dodgerblue', 
                linewidth=2.0,
                alpha=0.9)
        
        # Interceptor Start Marker (Blue Triangle)
        ax.scatter(data['I_X'].iloc[0], data['I_Y'].iloc[0], data['I_Z'].iloc[0], 
                   c='blue', marker='^', s=30, label='_nolegend_')

        # --- END STATE MARKERS ---
        last = data.iloc[-1]
        if hit:
            # Big Green Star for HIT
            ax.scatter(last['I_X'], last['I_Y'], last['I_Z'], 
                       c='lime', edgecolors='black', s=150, marker='*', zorder=10)
        else:
            # Red X for MISS
            ax.scatter(last['I_X'], last['I_Y'], last['I_Z'], 
                       c='red', s=50, marker='x', zorder=10)

    # 4. Styling and Labels
    ax.set_xlabel('Range X (m)', fontsize=11)
    ax.set_ylabel('Range Y (m)', fontsize=11)
    ax.set_zlabel('Altitude (m)', fontsize=11)
    ax.set_title(f'Detailed Trajectory Analysis (First 10 Sorties)', fontsize=14, pad=20)
    
    # Improve camera angle for better 3D perception
    ax.view_init(elev=25, azim=-45)

    # Custom Legend
    from matplotlib.lines import Line2D
    legend_elements = [
        Line2D([0], [0], color='crimson', lw=2, linestyle='--', label='Ballistic Target'),
        Line2D([0], [0], color='orange', lw=2, linestyle='--', label='Cruise Target'),
        Line2D([0], [0], color='purple', lw=2, linestyle='--', label='Hypersonic Target'),
        Line2D([0], [0], color='dodgerblue', lw=2, label='Interceptor Trajectory'),
        Line2D([0], [0], marker='^', color='w', markerfacecolor='blue', label='Interceptor Launch'),
        Line2D([0], [0], marker='*', color='w', markerfacecolor='lime', markersize=15, label='Intercept SUCCESS'),
        Line2D([0], [0], marker='x', color='w', markerfacecolor='red', markersize=10, label='Intercept FAILED'),
    ]
    ax.legend(handles=legend_elements, loc='upper right', framealpha=0.9)

    # 5. Save output
    plt.tight_layout()
    plt.savefig(OUTPUT_FILE, dpi=300)
    print(f"[SUCCESS] High-res plot saved to: {OUTPUT_FILE}")

if __name__ == "__main__":
    main()