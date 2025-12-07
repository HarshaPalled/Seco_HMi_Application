import psutil
from model_manager import ModelManager


class SystemMonitor:
    """Monitors system resources and performance metrics."""

    def __init__(self, process: psutil.Process):
        """Initialize the SystemMonitor instance.

        Args:
            process (psutil.Process): The current process whose CPU usage will
                be monitored.

        Attributes:
            process (psutil.Process): The monitored system process.
            peak_cpu_usage (float): Tracks the highest CPU usage recorded
                during runtime.
            last_detected_wakeword (str or None): Name of the last wakeword
                detected, if any.
        """
        self.process = process
        self.peak_cpu_usage = 0.0
        self.last_detected_wakeword = None

    def update_cpu_stats(self) -> float:
        """Update CPU usage statistics."""
        current_cpu_usage = self.process.cpu_percent(interval=None)

        if current_cpu_usage > self.peak_cpu_usage:
            self.peak_cpu_usage = current_cpu_usage

        return current_cpu_usage

    def get_cpu_info(self) -> tuple:
        """Get CPU core and affinity information.

        Returns:
            tuple: (cpu_core, affinity) information
        """
        try:
            cpu_core = self.process.cpu_num()
            affinity = self.process.cpu_affinity()
        except Exception as e:
            print(f"Exception getting CPU info: {e}")
            cpu_core = "N/A"
            affinity = "N/A"

        return cpu_core, affinity

    def display_results(self, model_manager: ModelManager, threshold: float):
        """Display inference results and system monitoring stats to the console.

        Args:
            model_manager (ModelManager): Model manager containing results.
            threshold (float): Detection threshold for identifying wakeword events.

        Prints:
            Console output showing model scores, detection status, CPU stats, and
            inference times.
        """
        current_cpu_usage = self.update_cpu_stats()

        print("\033[2J\033[H", end="")  # Clear screen and move cursor to top

        print("\n\n")
        print("#" * 100)
        print("Multi-Model Wakeword Detection - Sequential Processing")
        print("#" * 100)
        print()

        print(
            f"{'Model ID':<12} | {'Model Name':<25} | {'Score':<10} | {'Status':<26} | {'Inf Time (ms)':<13} | {'Avg (ms)':<10}"
        )
        print("-" * 120)

        detected_wakewords = []

        for model_id, result in sorted(model_manager.results_dict.items()):
            model_name = result["model_name"][:25]
            score = f"{result['score']:.6f}"
            status = (
                "🔴 WAKEWORD DETECTED!" if result["detected"] else "⚫ Listening..."
            )
            inf_time = model_manager.inference_times.get(model_id, 0.0)

            history = model_manager.inference_history.get(model_id, [])
            avg_inf_time = sum(history) / len(history) if history else 0.0

            if result["detected"]:
                detected_wakewords.append(result["model_name"])
                self.last_detected_wakeword = result["model_name"]

            print(
                f"{model_id:<12} | {model_name:<25} | {score:<10} | {status:<25} | {inf_time:>10.2f} ms | {avg_inf_time:>8.2f} ms"
            )

        print("\n" + "=" * 120)

        if detected_wakewords:
            wakeword_status = ", ".join(detected_wakewords)
        else:
            wakeword_status = "nothing"

        print(f"Wakeword: {wakeword_status}")
        print(f"Recently detected wakeword: {self.last_detected_wakeword or 'nothing'}")
        print(f"Threshold: {threshold}")

        cpu_core, affinity = self.get_cpu_info()

        print("\n[MONITOR]")
        print(f"  ↪ CPU usage      : {current_cpu_usage:.1f}%")
        print(f"  ↪ Peak CPU usage : {self.peak_cpu_usage:.1f}%")
        print(f"  ↪ Current core   : {cpu_core}")
        print(f"  ↪ Allowed cores  : {affinity}")

        total_inference_time = (
            sum(model_manager.inference_times.values())
            if model_manager.inference_times
            else 0.0
        )
        print(f"  ↪ Total inf time : {total_inference_time:.2f} ms")

        print("\nPress Ctrl+C to stop")

    def print_final_statistics(self, model_manager: ModelManager):
        """Print final performance statistics.

        Args:
            model_manager (ModelManager): Model manager to get statistics from.
        """
        print("\n" + "=" * 50)
        print("FINAL STATISTICS")
        print("=" * 50)

        stats = model_manager.get_final_statistics()
        for model_id, stat in stats.items():
            print(
                f"{model_id}: Avg={stat['avg_time']:.2f}ms, "
                f"Min={stat['min_time']:.2f}ms, Max={stat['max_time']:.2f}ms, "
                f"Samples={stat['samples']}"
            )

        print(f"Peak CPU usage: {self.peak_cpu_usage:.1f}%")
        print("Stopped successfully!")
