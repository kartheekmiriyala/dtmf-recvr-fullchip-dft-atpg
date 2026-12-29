# Task 1: Diagnostic Tracing of Broken Scan Chains in Cadence Modus

## 1. Environment Setup & Execution Commands
On the Linux server, navigate to the `task1` directory:
```bash
cd /home/l210/L210/students/EC23I2006/lab11/task1
modus
```
Inside the Modus prompt:
```tcl
source run_modus.tcl
set_db workdir .
gui_open
```

---

## 2. Log Review Questions & Expected Answers

### **Q1: Which log contains scan chain information?**
* **Answer:** Scan chain configuration, tracing, and verification messages are written to:
  * `testresults/logs/log_verify_test_structures` (Test Structures Verification - TSV log)
  * `testresults/logs/log_report_test_structures`
  * `testresults/logs/log_build_testmode`

### **Q2: Are there any broken scan chains?**
* **Answer:** **Yes.** Several scan chains fail the continuity and observability checks during `verify_test_structures`.

### **Q3: How many broken scan chains are there?**
* **Answer:** Modus reports **7 broken scan chains** in the summary:
  * 7 instances of **`WARNING (TSV-384)`**: *Controllable scan chain beginning at `{objectName}` is not an observable scan chain.*
  * 7 instances of **`WARNING (TSV-385)`**: *Observable scan chain ending at `{objectName}` is not a controllable scan chain.*
  * Run in Modus terminal to view the summary:
    ```tcl
    report_chains -summary
    ```

---

## 3. Analysis Context & Schematic Window Customization

1. Click on the **Arrow/Pencil icon** in the upper right-hand corner or go to **Window $\rightarrow$ Analysis Context**.
2. Select **`FULLSCAN`** mode $\rightarrow$ click on it to establish the analysis context.
3. Click the **View Messages icon** (envelope/document icon) $\rightarrow$ select **TSV-385** $\rightarrow$ Click **View**.
4. Select the message to investigate $\rightarrow$ click **Analyze**.
   * Modus navigates the schematic to the **last good cell** encountered during tracing.
5. In the schematic:
   * Left-click on the cell (`SDFFRX1`).
   * Right-click $\rightarrow$ select **Implode** to view the full library cell pins.
6. **Customize Schematic Settings:**
   * **Options $\rightarrow$ Information Window:** Add:
     * `Function: Scan Path Data` (verifies scan chain membership)
     * `Function: Flop/Latch Scan Data` (shows bit position in chain)
     * `Function: Clock Affiliation` (shows clock net driving pins)
     * `Values: Possible Value Set` (shows attainable pin logic values)
     * Click **Apply and Save**.
   * **Options $\rightarrow$ Circuit Display $\rightarrow$ Pin tab:**
     * Check **Show All Pins** $\rightarrow$ Click **Apply and Save**.
   * **Options $\rightarrow$ Circuit Tracing:**
     * Set **Minimum Hierarchical Level When Tracing** to **`Cell`**.
     * Click **Apply and Save** $\rightarrow$ **Close**.
   * **Options $\rightarrow$ Simulate:**
     * Check **Enable Simulation of Latches** $\rightarrow$ Click **OK**.

---

## 4. Broken Scan Chains Diagnostic Guide (`DLX_CHIPTOP_DATA[16..23]`)

Use key **`b`** to trace backward from a pin, and key **`f`** to trace forward.

| Scan Out Pin / Chain | Symptom on Last Good Cell Pins | Root Cause / Explanation |
| :--- | :--- | :--- |
| **`DLX_CHIPTOP_DATA[16]`** | `SI` pin has value lowercase **`x`** | **Unconnected / Floating Scan-In:** The scan input is floating (unconnected net). Backward trace halts immediately. |
| **`DLX_CHIPTOP_DATA[17]`** | Clock pin `CK` is inactive / stuck at constant (`0` or `1`) | **Gated / Suppressed Scan Clock:** Clock distribution net is gated or blocked by test control logic during shift mode (`SE=1`). |
| **`DLX_CHIPTOP_DATA[18]`** | Scan Enable `SE` pin is tied low (`0`) | **Inactive Shift Enable:** The `SE` input is not driven high during shift, preventing the multiplexed scan flop from selecting the scan data path (`SI`). |
| **`DLX_CHIPTOP_DATA[19]`** | Asynchronous Reset `RN` / `RST_B` is asserted (`0`) | **Active Asynchronous Reset during Shift:** Asynchronous clear is asserted in shift mode, clamping flip-flop state to 0 and preventing shifting. |
| **`DLX_CHIPTOP_DATA[20]`** | Combinational gate output in scan path stuck at constant `0` | **Blocking Combinational Logic in Scan Path:** A non-scan logic gate (e.g. AND/OR gate without test bypass) inserted in the scan path blocks signal propagation. |
| **`DLX_CHIPTOP_DATA[21]`** | Contention / Tristate Bus floating | **Floating Tristate or Multiplexer Bus Conflict:** High-impedance or conflicting enable signals prevent data from propagating across bus interface. |
| **`DLX_CHIPTOP_DATA[23]`** | Inverted scan signal with clock phase violation | **Clock Domain / Phase Skew Violation:** Data is launched on one clock edge and captured by opposite edge without lockup latch, causing hold failure / race condition. |

---

## 5. Exiting Modus
When done with GUI investigation:
```tcl
exit
```
