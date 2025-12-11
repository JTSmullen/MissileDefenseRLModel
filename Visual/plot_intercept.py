# ai made the plotting stuff

import pandas as pd
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import numpy as np

INPUT_FILE = 'flight_data.csv'
OUTPUT_IMG = 'mission_dashboard.png'
OUTPUT_TXT = 'mission_report.txt'

COSTS = {
    'STANDARD': 100,
    'FAST': 300,
    'AGILE': 3000
}

TACTICAL_DOCTRINE = {
    'BALLISTIC'   : 'AGILE', 
    'CRUISE'      : 'FAST',      
    'HYPERSONIC'  : 'STANDARD'
}

def load_and_process_data():
    try:
        df = pd.read_csv(INPUT_FILE)
        for col in ['Target_Type', 'Interceptor_Type', 'Hit_Status']:
            df[col] = df[col].astype(str).str.strip()
        return df
    except FileNotFoundError:
        print(f"Error: {INPUT_FILE} not found. Run the Ada simulation first.")
        exit()

def generate_episode_stats(df):
    episode_list = []
    
    for ep_id, group in df.groupby('Episode'):
        start_row = group.iloc[0]
        end_row = group.iloc[-1]
        
        is_hit = 'HIT' in group['Hit_Status'].values
        
        stats = {
            'Episode': ep_id,
            'Target': start_row['Target_Type'],
            'Interceptor': start_row['Interceptor_Type'],
            'Result': 'HIT' if is_hit else 'MISS',
            'Steps': len(group),
            'Final_Dist': end_row['Distance'],
            'Cost': COSTS.get(start_row['Interceptor_Type'], 0)
        }
        episode_list.append(stats)
        
    return pd.DataFrame(episode_list)

def print_text_report(stats_df, detailed_df):
    
    total_episodes = len(stats_df)
    total_hits = len(stats_df[stats_df['Result'] == 'HIT'])
    accuracy = (total_hits / total_episodes) * 100 if total_episodes > 0 else 0
    total_cost = stats_df['Cost'].sum()
    avg_cost = total_cost / total_episodes if total_episodes > 0 else 0
    
    report = []
    report.append("=======================================================")
    report.append("           MISSILE INTERCEPTION SYSTEM REPORT          ")
    report.append("=======================================================")
    report.append(f"Total Simulations : {total_episodes}")
    report.append(f"Successful Hits   : {total_hits}")
    report.append(f"Global Accuracy   : {accuracy:.2f}%")
    report.append(f"Total Budget Used : ${total_cost:,}")
    report.append(f"Avg Cost per Shot : ${avg_cost:.2f}")
    report.append("-------------------------------------------------------")
    
    report.append("PERFORMANCE BY TARGET TYPE:")
    targets = stats_df['Target'].unique()
    for t in targets:
        subset = stats_df[stats_df['Target'] == t]
        if len(subset) == 0: continue
        hits = len(subset[subset['Result'] == 'HIT'])
        acc = (hits / len(subset)) * 100
        report.append(f"  > {t.ljust(12)} : {acc:.1f}% Accuracy ({hits}/{len(subset)})")
        
    report.append("-------------------------------------------------------")
    
    report.append("TACTICAL DECISIONS (Matchup Matrix):")
    report.append(f"{'Target':<12} | {'Selected Interceptor':<20} | {'Count':<5} | {'Evaluation'}")
    
    matchups = stats_df.groupby(['Target', 'Interceptor']).size().reset_index(name='Count')
    
    for index, row in matchups.iterrows():
        t = row['Target']
        i = row['Interceptor']
        c = row['Count']
        
        recommended = TACTICAL_DOCTRINE.get(t, 'UNKNOWN')
        
        comment = ""
        if i == recommended:
            comment = "OPTIMAL ($)"
        elif i == 'AGILE' and recommended != 'AGILE':
            comment = "OVERSPEND ($$$)"
        elif COSTS.get(i, 0) < COSTS.get(recommended, 3000):
            comment = "CHEAP / RISKY"
        else:
            comment = "SUB-OPTIMAL"
        
        report.append(f"{t:<12} | {i:<20} | {c:<5} | {comment}")

    report.append("=======================================================")
    
    full_report = "\n".join(report)
    print(full_report)
    
    with open(OUTPUT_TXT, "w") as f:
        f.write(full_report)
    print(f"\n[INFO] Text report saved to {OUTPUT_TXT}")

def create_dashboard(df_raw, df_stats):
    """Creates a visual dashboard with 3D paths and 2D charts."""
    
    fig = plt.figure(figsize=(18, 10))
    fig.suptitle('Missile Defense System - Post-Mission Analysis', fontsize=16)

    ax3d = fig.add_subplot(1, 2, 1, projection='3d')
    
    t_colors = {'BALLISTIC': 'crimson', 'CRUISE': 'orange', 'HYPERSONIC': 'purple'}
    
    sample_eps = df_stats['Episode'].head(50)
    
    for ep in sample_eps:
        flight = df_raw[df_raw['Episode'] == ep]
        if flight.empty: continue
        t_type = flight['Target_Type'].iloc[0]
        hit = "HIT" in flight['Hit_Status'].values
        
        ax3d.plot(flight['M_X'], flight['M_Y'], flight['M_Z'], 
                  color=t_colors.get(t_type, 'gray'), alpha=0.4, linestyle='--')
        
        style = '-' if hit else ':'
        color = 'dodgerblue' if hit else 'red'
        ax3d.plot(flight['I_X'], flight['I_Y'], flight['I_Z'], 
                  color=color, alpha=0.6, linewidth=1, linestyle=style)
        
        if hit:
            last = flight.iloc[-1]
            ax3d.scatter(last['M_X'], last['M_Y'], last['M_Z'], c='lime', s=20, marker='*')

    ax3d.set_title(f'Flight Paths (First {len(sample_eps)} Episodes)')
    ax3d.set_xlabel('Range X')
    ax3d.set_ylabel('Range Y')
    ax3d.set_zlabel('Altitude')

    ax_bar = fig.add_subplot(2, 2, 2)
    success_rates = df_stats.groupby('Target')['Result'].apply(lambda x: (x == 'HIT').mean() * 100)
    colors = [t_colors.get(x, 'gray') for x in success_rates.index]
    
    if not success_rates.empty:
        bars = ax_bar.bar(success_rates.index, success_rates.values, color=colors, alpha=0.7)
        ax_bar.set_ylim(0, 110)
        ax_bar.set_ylabel('Success Rate (%)')
        ax_bar.set_title('Interception Accuracy')
        
        for bar in bars:
            height = bar.get_height()
            ax_bar.text(bar.get_x() + bar.get_width()/2., height,
                        f'{height:.1f}%', ha='center', va='bottom')

    ax_pie = fig.add_subplot(2, 2, 4)
    usage = df_stats['Interceptor'].value_counts()
    
    i_colors = {'STANDARD': 'green', 'FAST': 'royalblue', 'AGILE': 'firebrick'}
    pie_colors = [i_colors.get(x, 'gray') for x in usage.index]
    
    if not usage.empty:
        ax_pie.pie(usage, labels=usage.index, autopct='%1.1f%%', colors=pie_colors, startangle=140)
        ax_pie.set_title('Interceptor Selection Distribution')

    plt.tight_layout(rect=[0, 0.03, 1, 0.95])
    plt.savefig(OUTPUT_IMG, dpi=150)
    print(f"[INFO] Dashboard saved to {OUTPUT_IMG}")

if __name__ == "__main__":
    print("Loading data...")
    raw_data = load_and_process_data()
    
    print("Computing statistics...")
    stats_data = generate_episode_stats(raw_data)
    
    print_text_report(stats_data, raw_data)
    
    print("Generating dashboard...")
    create_dashboard(raw_data, stats_data)
    
    print("Done.")