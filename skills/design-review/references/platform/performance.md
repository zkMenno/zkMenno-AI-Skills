# Platform guides: performance

From Chrome Modern Web Guidance (Apache-2.0). Each guide starts at its anchor; see `INDEX.md`.


<a id="batch-analytics-events"></a>

## Debounce and batch multiple analytics events

Most analytics, telemetry, and Core Web Vitals analytics data is lower priority than responding to the user, so you can safely defer sending it until the user leaves the page. The exception to this is if you need to deliver real-time updates, in which case timeliness matters.

The optimal way to provide real-time analytics updates, while still minimizing beacons, is to use `fetchLater()` with the `activateAfter` configuration option. This allows you to effectively debounce and batch all analytics events that occur within a given time window into a single beacon, that is reliably sent even if the user leaves the page before the timeout expires.

### How to implement

1. **Schedule the request:** As soon as any relevant analytics data is available, call `fetchLater()` with your data payload and pass an `activateAfter` value. This queues the data to be sent after that amount of time passes, or if the user leaves the page beforehand.

2. **Batch multiple events together:** If a new analytics event occurs before the `activateAfter` timeout expires, abort the previously scheduled request and call `fetchLater()` again (with the same `activateAfter` value) with the full event queue in a single payload.

3. **Reset the event queue when the timeout expires:** If a new analytics event occurs after the scheduled beacon has successfully sent (i.e. the `fetchLater()` result's `activated` value is `true`), reset the event queue.

3. **Let the browser handle the rest:** If the user navigates away or closes the tab before the `activateAfter` timeout expires, the browser will still reliably send the payload from your most recent `fetchLater()` call.

### Example code

This code tracks all `load` and `click` events on a page, and batches together all events that occur within a 10-second timeout.

```javascript
// Replace with your analytics endpoint.
const ANALYTICS_ENDPOINT = '/path/to/analytics/endpoint';

// Replace with a time window of your choice. All analytics events that
// occur within this time window will be batched together.
const BATCH_WINDOW = 10 * 1000;

// The maximum number of events to batch. Pick a number that is unlikely
// to overflow the fetchLater() quota for the page.
const MAX_QUEUE_SIZE = 100;

const eventQueue = [];
let fetchLaterResult;
let fetchLaterController;

function trackEvent(eventData) {
  // If the previously queued beacon has already been sent, or if the
  // max queue size has been met, reset the queue.
  if (fetchLaterResult?.activated || eventQueue.length > MAX_QUEUE_SIZE) {
    fetchLaterController = null;
    fetchLaterResult = null;
    eventQueue.length = 0;
  }

  eventQueue.push(eventData);

  // Abort any pending beacons before creating a new one.
  if (fetchLaterController) {
    fetchLaterController.abort();
  }
  fetchLaterController = new AbortController();

  // Schedule a fetch for the events to be sent when the batch window expires.
  // IMPORTANT: wrap the call in a try/catch to handle quota errors.
  try {
    fetchLaterResult = fetchLater(ANALYTICS_ENDPOINT, {
      method: 'POST',
      headers: {'content-type': 'application/json'},
      body: JSON.stringify(eventQueue),
      signal: fetchLaterController.signal,
      activateAfter: BATCH_WINDOW,
    });
  } catch (error) {
    // Handle errors as needed.
  }
}

// Track page loads.
window.addEventListener('load', () => {
  trackEvent({type: 'page_load'});
});

// Track click events.
window.addEventListener('click', (event) => {
  trackEvent({type: 'click', target: serializeElement(event.target)});
});
```

### Best Practices

- **DO** use `fetchLater()` with the `activateAfter` option set to batch multiple analytics events that occur within close proximity of each other.
- **DO** use an `AbortController` to cancel the pending fetch in cases where a new analytics event occurs.
- **DO** check to ensure you do not batch too many events together and exceed the `fetchLater()` quota (currently roughly 64KB per origin).
- **DO** wrap calls to `fetchLater()` in a `try/catch` to handle quota errors.
- **DO** feature detect the presence of `fetchLater()` on `globalThis` and implement a fallback strategy for browsers that don't support the API.
- **DO NOT** use a `ReadableStream` object for the request body, as that will error.

### Browser support and fallback strategies

Browser support for fetchLater: Limited availability.
Supported by: Chrome 135 (Apr 2025) and Edge 135 (Apr 2025).
Unsupported in: Firefox and Safari.. Therefore, a fallback strategy is typically required.

However, given the improved reliability and performance benefits of this API, `fetchLater()` should be used if the browser supports it.

#### `fetchLater()` polyfill

Use the following minimal `fetchLater()` polyfill, which implements the API as closely as possible in unsupporting browsers.

The only notable behavior difference with this polyfill is instead of sending the payload when the user leaves the page, it sends it whenever the page's `visibilityState` changes to "hidden", since this is the most reliable end-of-session signal that's widely available today.

```js
globalThis.fetchLater ??= function fetchLater(url, init = {}) {
  let timeoutHandle;
  let activated = false;

  function sendNow() {
    if (!(init.signal && init.signal.aborted)) {
      // Use fetch keepalive if the browser supports it or if custom fetch
      // parameters are specified (e.g. custom headers or methods).
      // Otherwise fall back to `navigator.sendBeacon()`.
      if (
        'keepalive' in Request.prototype ||
        init.method !== 'POST' ||
        init.headers
      ) {
        fetch(url, Object.assign({}, init, {keepalive: true}));
        activated = true;
      } else {
        activated = navigator.sendBeacon(url, init.body);
      }
    }
    destroy();
  }

  function destroy() {
    document.removeEventListener('visibilitychange', sendNow);
    clearTimeout(timeoutHandle);
  }

  if (document.visibilityState === 'hidden') {
    // If the beacon was created while the page is already hidden, send data
    // ASAP but wait until the next microtask to allow all sync code to run.
    queueMicrotask(sendNow);
  } else {
    document.addEventListener('visibilitychange', sendNow);

    if (typeof init.activateAfter === 'number' && init.activateAfter >= 0) {
      timeoutHandle = setTimeout(sendNow, init.activateAfter);
    }
  }

  if (init.signal) {
    init.signal.addEventListener('abort', destroy);
  }

  return {
    get activated() {
      return activated;
    },
  };
};
```

---


<a id="break-up-long-tasks"></a>

## Break Up Long Tasks

Heavy computations or long loops can block the main thread, delaying event handlers and causing poor Interaction to Next Paint (INP) responsiveness. To prevent this, yield control back to the browser periodically with `scheduler.yield()`, which pauses an already-running task so the browser can handle pending user input and rendering before continuing.

`scheduler.yield()` only splits a single running task—it does not order separate work streams (`'user-blocking'`, `'user-visible'`, `'background'`), defer non-urgent background work before it starts, or abort and reprioritize queued tasks via `TaskController`. **DO NOT** replace `scheduler.postTask()` or `TaskController` with `scheduler.yield()` alone when scheduling work at different priorities; see `schedule-tasks-by-priority` (via `npx -y modern-web-guidance@latest retrieve "schedule-tasks-by-priority"`). When a background task scheduled with `scheduler.postTask()` itself exceeds 50ms, combine both APIs by calling `await scheduler.yield()` inside the `postTask()` callback—continuations automatically inherit the enclosing task's priority and `TaskSignal`.

#### Breaking up long tasks

Use `scheduler.yield()` inside async functions to break up work.

```javascript
async function processLargeArray(items) {
  // DO: Set a time-based deadline 50 milliseconds into the future. 50
  // milliseconds is the boundary for when a task becomes a long task.
  let deadline = performance.now() + 50; // 50ms budget

  for (const item of items) {
    // Process the item
    processItem(item);
    
    // MANDATORY: Yield to the main thread periodically to keep the UI
    // responsive. This can be done by checking if the deadline set earlier
    // has been exceeded. When it has been, yield, then reset the deadline
    // another 50 milliseconds into the future.
    if (performance.now() >= deadline) {
      await scheduler.yield();
      deadline = performance.now() + 50;
    }
  }
}
```

#### Fallback strategies

Browser support for Scheduler API: Limited availability.
Supported by: Chrome 129 (Sep 2024), Edge 129 (Sep 2024), and Firefox 142 (Aug 2025).
Unsupported in: Safari.

If your Baseline target does not support the Scheduler API, implement a fallback using `setTimeout` so long loops still yield to the main thread without throwing. (If combining `scheduler.yield()` with `scheduler.postTask()`, feature-detect `postTask` separately as well.)

##### Fallback for `scheduler.yield()`

```javascript
async function processLargeArrayWithFallback(items) {
  // DO: Set a time-based deadline 50 milliseconds into the future.
  let deadline = performance.now() + 50;

  for (const item of items) {
    processItem(item);
    
    // MANDATORY: Yield to the main thread periodically to keep the UI responsive.
    if (performance.now() >= deadline) {
      // DO: Feature detect scheduler.yield
      if ('scheduler' in window && 'yield' in window.scheduler) {
        await scheduler.yield();
      } else {
        // DO: Fallback to setTimeout for older browsers
        await new Promise(resolve => setTimeout(resolve, 0));
      }
      deadline = performance.now() + 50;
    }
  }
}
```

---


<a id="calculate-total-foreground-time"></a>

## Calculate total foreground time

This guide details how to accurately calculate the total time a user spends actively viewing a page. Traditional metrics like time-on-page often incorrectly include time spent with the page in the background. By using the `VisibilityStateEntry` API, you can measure only the "foreground time," providing a better metric of user engagement.

### Implementing foreground time calculation

The `PerformanceTimeline` API exposes visibility state changes as performance entries. Rather than reacting to `visibilitychange` events and manually accumulating time throughout a session, you can query the entire visibility history at any time.

MANDATORY: You must query the `visibility-state` performance entries to calculate the true foreground time.

```javascript
/**
 * Calculates total time the page was in the visible state.
 *
 * @returns {number} Total foreground time in milliseconds.
 */
function getTotalForegroundTime() {
  // MANDATORY: Query the visibility-state entries from the performance timeline.
  const entries = performance.getEntriesByType('visibility-state');

  // Fallback: If the browser does not support VisibilityStateEntry,
  // the API will gracefully return an empty array.
  if (entries.length === 0) {
    // Return total time since navigation start as a fallback.
    return performance.now();
  }

  let totalForegroundTime = 0;

  for (let i = 0; i < entries.length; i++) {
    // Only calculate duration for periods where the state was 'visible'
    if (entries[i].name === 'visible') {
      const start = entries[i].startTime;

      // The end time is the start time of the next state change,
      // or the current time if this is the final entry.
      const end = i + 1 < entries.length
          ? entries[i + 1].startTime
          : performance.now();

      totalForegroundTime += (end - start);
    }
  }

  return totalForegroundTime;
}
```

### Fallbacks & browser support

Browser support for Page visibility state performance entries: Limited availability.
Supported by: Chrome 115 (Jul 2023) and Edge 115 (Jul 2023).
Unsupported in: Firefox and Safari.

The `VisibilityStateEntry` API is a modern addition to the Performance Timeline and may not be supported in all browsers.

Because `performance.getEntriesByType('visibility-state')` returns an empty array in unsupported browsers, feature detection is built into the calculation flow. You should always check if entries are returned before proceeding.

If the API is unsupported, the recommended fallback is to return `performance.now()`. This represents the total time since navigation, which serves as a reasonable upper bound for engagement time when visibility state history is unavailable.

```javascript
const entries = performance.getEntriesByType('visibility-state');

// If the array is empty, the API is likely unsupported.
if (entries.length === 0) {
  // Fallback: Return total time since page load.
  return performance.now();
}
```

---


<a id="conditional-async-dependencies"></a>

## Conditional Async Dependencies

Top-level `await` allows modules to act as asynchronous functions, meaning they can pause module execution to await promises. This is extremely useful for conditionally loading async dependencies—like polyfills or heavy secondary libraries—only when required by the browser. 

By utilizing top-level await, you can encapsulate the conditional loading logic inside a single module, effectively preventing downstream consumer modules from executing until the dependency is fully loaded and ready.

#### Conditional polyfill pattern

While top-level `await` can be used to conditionally load any async dependency that's a module, a good use of the conditional dependency loading pattern is to conditionally load polyfills for browsers that don't support a specific feature. This approach encapsulates feature detection and the dynamic import inside a single dependency module.

In the following case, the `popover` attribute polyfill is conditionally loaded if it isn't present on `HTMLElement.prototype`:

```javascript
// conditionally-load-polyfill.js

// Check if the feature is missing before doing work.
// MANDATORY: Prefer checking HTMLElement.prototype over window or document
// when checking for a global DOM attribute or property like popover.
if (!('popover' in HTMLElement.prototype)) {
  // Use top-level await to pause the execution of any module that imports this file 
  // until the polyfill finishes downloading and executing.
  await import('/path/to/popover-polyfill.js');
}

// Export a marker if needed by your application
export const polyfillLoaded = true;
```

```javascript
// main.js

// MANDATORY: Because conditionally-load-polyfill.js uses top-level await, 
// this import will block execution of main.js until the polyfill is ready.
import './conditionally-load-polyfill.js';

// Now it is safe to use the feature (e.g., showing a popover)
const myPopover = document.getElementById('my-popover');
if (myPopover) {
  myPopover.showPopover();
}
```

#### Sequencing module imports and avoiding the pre-Safari 27 bug

**MANDATORY:** You must structure your module graph so the top-level `await` module is imported from a single entry point and completes before downstream modules evaluate:

* **DO NOT place sibling static imports in an entry file** (for example, `import './conditionally-load-polyfill.js'; import './app.js';`). Per the ECMAScript module evaluation specification, top-level `await` only suspends the parent module that imports it—not sibling static imports—so `./app.js` will evaluate concurrently in all browsers before the polyfill finishes loading.
* **DO NOT import the top-level `await` module from multiple sibling modules simultaneously** (for example, having both `a.js` and `b.js` statically import `./conditionally-load-polyfill.js`). While [Safari 27 fixed WebKit's module loader](https://webkit.org/blog/18227/fixing-top-level-await-in-safari/) to support concurrent imports of top-level `await` modules per spec, Safari 15–26.6 fails when multiple modules simultaneously import a module containing a top-level `await` (see [MDN browser compatibility](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Operators/await#browser_compatibility)).

Instead, choose one of two patterns depending on your module structure:

1. **Single entry module (shown in `main.js` above):** If your entry module runs the dependent initialization logic directly, statically import `./conditionally-load-polyfill.js` at the top of that module and run your code in its body.
2. **Bootstrapping separate application modules:** If your entry module delegates to downstream application modules (such as `./app.js`), chain dynamic `import()` calls with top-level `await` so `./app.js` is only fetched and evaluated after the polyfill module resolves:

```javascript
// main.js

// MANDATORY: Chain dynamic imports with top-level await when bootstrapping separate
// application modules so './app.js' waits for the polyfill to finish loading.
// DO NOT use sibling static imports (`import './conditionally-load-polyfill.js'; import './app.js';`),
// which evaluate concurrently and execute './app.js' before the polyfill is ready.
await import('./conditionally-load-polyfill.js');
await import('./app.js');
```

#### Fallback strategies

Baseline status for Top-level await: Newly available. It's been Baseline since 2026-09-14.
Supported by: Chrome 89 (Mar 2021), Edge 89 (Mar 2021), Firefox 89 (Jun 2021), and Safari 27 (Sep 2026).

While basic top-level `await` has been supported across major browsers since 2021 (Chrome 89, Edge 89, Firefox 89, and Safari 15), it only reached full spec compliance in [Safari 27](https://webkit.org/blog/18227/fixing-top-level-await-in-safari/) (see [MDN browser compatibility](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Operators/await#browser_compatibility)).

* **Safari 15–26.6:** As long as you follow the single-entry-point pattern in the previous section so multiple sibling modules do not concurrently import the top-level `await` module, you can safely rely on top-level `await` without an additional fallback.
* **Legacy browsers (pre-2021):** If your application must support browsers without any top-level `await` support, avoid top-level `await` and wrap your conditional `import()` orchestration in a standard `async` function or `.then()` promise chain.

---


<a id="custom-ml-model-inference"></a>

## Running custom machine learning models in the browser

Running your own model weights in the browser keeps user data on the device and removes server inference costs. Use this guide when your app ships its own model or model layers, such as a classifier head on top of embeddings, a small vision or audio model, or a custom neural network layer.

> [!NOTE]
> If a browser-provided model covers the task and your users are on devices with browsers that support them, you don't need to ship weights. For summarizing, translating, detecting languages, or general prompting, see `summarizer` (via `npx -y modern-web-guidance@latest retrieve "summarizer"`), `translator` (via `npx -y modern-web-guidance@latest retrieve "translator"`), `language-detection` (via `npx -y modern-web-guidance@latest retrieve "language-detection"`), and `language-model` (via `npx -y modern-web-guidance@latest retrieve "language-model"`). For general-purpose GPU math that isn't a neural network, see `data-parallel-computation` (via `npx -y modern-web-guidance@latest retrieve "data-parallel-computation"`).

### Choose how to run the model

- **WebGPU compute shaders (this guide):** models and layers you define yourself, such as dense (fully connected) layers, small multilayer perceptrons, classifier heads, similarity scoring, or custom operators. You control the weight format, the precision, and the fallback.
- **An ML runtime with a WebGPU backend:** standard architectures exported from a training framework, such as transformers, convolutional networks, or speech models with dozens of operator types. Writing and maintaining WGSL kernels for every operator may not be practical. See [Alternative solutions](#alternative-solutions).

To decide, ask: does the model use only a few operators that you can write as compute shaders? If yes, use WebGPU directly. If the model is a large standard architecture, use a runtime.

WebGPU provides compute shaders, general-purpose storage buffers, workgroup shared memory, and optional 16-bit floating-point (`f16`) shader arithmetic, which efficient neural network inference relies on.

### Create the GPU device

Create the device only when the user asks for the feature.

Request a new adapter each time you create a device, including after device loss: an adapter can create only one device.

- `requestAdapter()` resolves to `null` when no suitable GPU is available. `requestDevice()` can reject, for example when the requested features or limits aren't supported. Treat both cases as "use the fallback".
- Request only the optional features and limits your app uses. A device enforces exactly the limits it was created with, so an app that requests only what it needs gets the same validation errors on every device, instead of depending on the limits of the development machine. Higher limits can also cost performance on some devices.
- Request `shader-f16` only when the app uses `f16` and the adapter supports it. Requesting an unsupported feature makes `requestDevice()` reject.
- The default `maxStorageBufferBindingSize` (128 MiB) and `maxBufferSize` (256 MiB) are enough for most apps. Request larger limits only when your data needs them, and no more than the adapter supports.

```js
const LARGE_BUFFER_BYTES = 1024 * 1024 * 1024; // 1 GiB: set this to the largest buffer your app creates

// Returns null when the GPU path isn't available; use the fallback then.
async function createGpuDevice({ f16 = false, largeBuffers = false } = {}) {
  if (!('gpu' in navigator)) return null;
  try {
    const adapter = await navigator.gpu.requestAdapter(); // New adapter per device
    if (!adapter) return null;
    // Only request what's needed. The device enforces exactly the features and limits it
    // was created with, so exceeding a default limit fails on every device, not only on
    // users' devices with lower limits than the development machine.
    const supportsF16 = f16 && adapter.features.has('shader-f16');
    const requiredLimits = {};
    if (largeBuffers) {
      requiredLimits.maxBufferSize = Math.min(LARGE_BUFFER_BYTES, adapter.limits.maxBufferSize);
      requiredLimits.maxStorageBufferBindingSize =
        Math.min(LARGE_BUFFER_BYTES, adapter.limits.maxStorageBufferBindingSize);
    }
    const device = await adapter.requestDevice({
      requiredFeatures: supportsF16 ? ['shader-f16'] : [],
      requiredLimits,
    });
    return { device, supportsF16 };
  } catch {
    return null;
  }
}
```

If you need more resources, for example to process datasets as large as the GPU allows, request the adapter's maximums instead. Check the resulting `device.limits` before allocating, because the maximums differ between devices:

```js
const device = await adapter.requestDevice({
  requiredLimits: {
    maxBufferSize: adapter.limits.maxBufferSize,
    maxStorageBufferBindingSize: adapter.limits.maxStorageBufferBindingSize,
  },
});
```

This guide stores weights as `f16` when the GPU supports it, so it requests `f16`. Small models fit in the default buffer limits; pass `largeBuffers: true` only when the largest weight buffer is bigger than 128 MiB:

```js
const gpu = await createGpuDevice({ f16: true, largeBuffers: false });
if (!gpu) return useCpuFallback();
const { device, supportsF16 } = gpu;
```

### Choose `f16` or `f32` precision

- **`f16` (half precision):** half the memory and memory bandwidth of `f32`, and faster arithmetic on GPUs with native `f16` support. Its range is about ±65,504 with roughly 3 decimal digits of precision.
- **`f32` (single precision):** about 7 decimal digits and a much wider range.

`f16` requires the `shader-f16` feature. Summing hundreds of `f16` values loses accuracy, so accumulate long sums in `f32` even when you store data as `f16`.

**Recommendation:**

- Use `f16` to store weights and inputs, which is enough for most inference.
- Use `f32` when the GPU doesn't support `shader-f16`, for values outside the `f16` range or that need more precision, and for accumulating long sums.

If you publish weight files in both precisions, download the `f16` file only when `supportsF16` is true, which halves the download.

### Load and cache model weights

Weight files can be tens to hundreds of megabytes. Choose when to download them:

- **On-demand loading:** when the model powers a feature that only some users use, download the weights when the user first uses that feature.
- **Default loading:** when the model is central to the app, start the download early, for example after the page has loaded or while the browser is idle, so the model is ready when the user needs it. Show progress for large files.

Store the weights with the Cache API so later visits don't download them again.

### Upload weights to GPU buffers

Upload static weights once, and per inference call only write the new input.

`writeBuffer()` byte counts and storage buffer bindings must be multiples of 4 bytes. `f32` values are always aligned, but an odd-length `f16` array is not, so pad it by one element:

```js
// Converts f32 values to the GPU storage format, padded to a multiple of 4 bytes.
function toGpuArray(float32Values, supportsF16) {
  if (!supportsF16) return float32Values;
  const length = float32Values.length + (float32Values.length % 2);
  if (typeof Float16Array !== 'function') {
    return toHalfBits(float32Values, length); // See "`Float16Array` fallback"
  }
  const half = new Float16Array(length);
  half.set(float32Values); // Converts each value to f16
  return half;
}

function createStorageBuffer(device, data) {
  const buffer = device.createBuffer({
    size: data.byteLength,
    usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST,
  });
  device.queue.writeBuffer(buffer, 0, data);
  return buffer;
}
```

### Run the inference kernel

This dense layer computes `output = ReLU(W · x + b)`. It reads `f16` or `f32` values through a type alias, and accumulates in `f32`, as recommended above. The uniform struct is padded to 16 bytes to match the 16-byte uniform buffer:

```js
function createDenseLayerModule(device, supportsF16) {
  const header = supportsF16 ? 'enable f16;\nalias wtype = f16;' : 'alias wtype = f32;';
  return device.createShaderModule({
    code: `
      ${header}
      struct Dims { inputSize: u32, outputSize: u32, _pad0: u32, _pad1: u32 };

      @group(0) @binding(0) var<uniform> dims: Dims;
      @group(0) @binding(1) var<storage, read> weights: array<wtype>;
      @group(0) @binding(2) var<storage, read> inputVec: array<wtype>;
      @group(0) @binding(3) var<storage, read> biasVec: array<wtype>;
      @group(0) @binding(4) var<storage, read_write> outputVec: array<f32>;

      @compute @workgroup_size(64)
      fn main(@builtin(global_invocation_id) id: vec3u) {
        let row = id.x;
        if (row >= dims.outputSize) { return; } // Guard the last partial workgroup
        var sum = f32(biasVec[row]);
        let rowOffset = row * dims.inputSize;
        for (var col = 0u; col < dims.inputSize; col++) {
          sum += f32(weights[rowOffset + col]) * f32(inputVec[col]);
        }
        outputVec[row] = max(0.0, sum);
      }
    `,
  });
}

// Uniform buffer: [inputSize, outputSize, padding, padding]
const dimsBuffer = device.createBuffer({ size: 16, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
device.queue.writeBuffer(dimsBuffer, 0, new Uint32Array([inputSize, outputSize, 0, 0]));
```

This kernel is written for the first layer of a network. For later layers, read `inputVec` as `f32`, because each layer writes `f32` output. Skip ReLU on the output layer, for example with a `relu` flag in `Dims` and `select(sum, max(0.0, sum), dims.relu == 1u)`.

Dispatch `Math.ceil(outputSize / 64)` workgroups and copy `outputVec` to a `MAP_READ` staging buffer. Wrap `encoder.finish()` and `submit()` in a `'validation'` error scope, as shown in [Handle GPU errors and device loss](#handle-gpu-errors-and-device-loss), and throw if `popErrorScope()` reports an error. Otherwise `mapAsync()` resolves with zeroed or stale data, and the caller never switches to the CPU fallback. Then read the result with `await stagingBuffer.mapAsync(GPUMapMode.READ)`.

This kernel computes one output row per thread. For large matrix multiplications, tile the inputs into `var<workgroup>` shared memory so that each workgroup reuses loaded values.

### Run inference off the main thread

Run weight loading and inference in a dedicated module Worker so input, scrolling, and rendering stay responsive. WebGPU and the Cache API are available in workers. Load the model on the first request rather than when the worker starts:

```js
// main.js
const worker = new Worker(new URL('./inference-worker.js', import.meta.url), { type: 'module' });
worker.addEventListener('message', ({ data }) => renderResult(data.output));
runButton.addEventListener('click', () => worker.postMessage({ type: 'infer', input }));
```

```js
// inference-worker.js
let modelPromise = null; // Weights, plus the GPU resources or null for the CPU fallback
let queue = Promise.resolve();

self.addEventListener('message', ({ data }) => {
  if (data.type !== 'infer') return;
  // Run one inference at a time: the staging buffer can't be mapped twice at once.
  queue = queue.then(() => infer(data.input));
});

async function infer(input) {
  modelPromise ??= loadModel(); // Weights, device, and pipeline: created once, on demand
  try {
    const model = await modelPromise;
    let output = null;
    if (model.gpu) {
      try {
        output = await model.gpu.run(input);
      } catch {
        model.gpu.device.destroy(); // Release GPU memory, and stop using the GPU path
        model.gpu = null;
      }
    }
    output ??= runOnCpu(model.weights, input); // denseLayerOnCpu() for each layer
    self.postMessage({ type: 'result', output });
  } catch (err) {
    modelPromise = null; // Loading the weights failed: allow a retry
    self.postMessage({ type: 'error', message: err.message });
  }
}
```

`loadModel()` returns `gpu: null` when the GPU path isn't available, so a failed GPU setup doesn't prevent CPU inference.

### Handle GPU errors and device loss

GPU setup and execution can fail after detection succeeds. Most WebGPU calls don't throw: `createBuffer()`, `createBindGroup()`, encoder commands such as `dispatchWorkgroups()` or `draw()`, and `submit()` report validation and out-of-memory errors to error scopes, or to the device's `uncapturederror` event, and return objects that are silently invalid. An invalid submit is dropped, and `mapAsync()` can still resolve with stale or zeroed data. One exception: `device.queue.writeBuffer()` throws an `OperationError` when the number of bytes to write isn't a multiple of 4, which is why `f16` data needs padding. In each case, switch to the fallback (a CPU implementation for computations, or another renderer for graphics) instead of using the result:

- **Setup fails:** `createGpuDevice()` returns `null`, `createComputePipelineAsync()` or `createRenderPipelineAsync()` rejects, or an error scope around buffer and bind group creation reports an error.
- **Data exceeds the device limits:** buffers larger than `maxBufferSize`, or bindings larger than `maxStorageBufferBindingSize`, produce a validation error. Check sizes before allocating.
- **The GPU runs out of memory:** allocation failures are reported as a `GPUOutOfMemoryError` through an `'out-of-memory'` error scope.
- **A run fails:** wrap each run's `encoder.finish()` and `submit()` in a `'validation'` error scope, because invalid encoder commands are reported when the encoder finishes. Discard the result if the scope reports an error. `mapAsync()` rejects if the device is lost, and `popErrorScope()` then resolves to `null`.
- **An error escapes every scope:** it's reported to the `uncapturederror` event.
- **The device is lost** (driver reset or GPU process crash): `device.lost` resolves. Switch to the fallback, or create a new device with a new adapter.

```js
// Setup: check limits, then capture allocation and validation errors.
const maxBytes = Math.min(device.limits.maxBufferSize, device.limits.maxStorageBufferBindingSize);
if (data.byteLength > maxBytes) return useFallback();

device.pushErrorScope('out-of-memory');
device.pushErrorScope('validation');
const dataBuffer = device.createBuffer({
  size: data.byteLength,
  usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST,
});
const validationError = await device.popErrorScope(); // Scopes pop in reverse order
const oomError = await device.popErrorScope();
if (validationError || oomError) return useFallback();
device.queue.writeBuffer(dataBuffer, 0, data); // Write only to a buffer known to be valid

// Each run: an invalid command buffer is dropped without an exception.
device.pushErrorScope('validation');
device.queue.submit([encoder.finish()]);
if (await device.popErrorScope()) return useFallback();

// Errors outside any error scope, and device loss. One failure can trigger several of
// these (a single invalid pass reports errors from both finish() and submit()), so react
// only while this device is still the active one.
device.addEventListener('uncapturederror', () => {
  if (gpu?.device === device) useFallback();
});
device.lost.then((info) => {
  if (info.reason !== 'destroyed' && gpu?.device === device) useFallback();
});
```

In this snippet, `gpu` holds the active GPU resources after setup succeeds. `useFallback()` switches to the fallback, destroys the device, and sets `gpu` to `null`. Make it safe to call more than once, for example with a flag that records that the fallback is already active.

### Verify before finishing

Test the result. Check each of these, and fix and re-test any that fail:

- **No WebGPU:** with WebGPU unavailable, or with `requestAdapter()` resolving to `null`, inference still produces results on the CPU.
- **Precision:** `f16` storage is used only when `shader-f16` is available, and odd-length `f16` arrays are padded.
- **Responsiveness:** the page keeps responding to input while weights load and inference runs.
- **On demand:** no weights download before the user asks for the feature.
- **Caching:** reloading the page doesn't download the weights again.

### Alternative solutions

For standard model architectures, an ML runtime may be more practical than hand-written kernels. Several open-source runtimes run models in the browser with a WebGPU backend and a WebAssembly backend, for example MediaPipe, ONNX Runtime Web, TensorFlow.js, Transformers.js, and WebLLM. Choose based on the model formats and tasks your project needs.

When you use a runtime, apply the same practices as the native path:

- Select the WebGPU backend only after `requestAdapter()` resolves to a non-null adapter, and select the WebAssembly backend otherwise.
- Load `f16` or `q4f16` model variants only when `shader-f16` is available.
- Run the runtime in a Web Worker, load the model on demand, and cache model files.
- If creating a WebGPU session or running inference fails, recreate it with the WebAssembly backend.

### Fallback strategies

#### WebGPU fallback

Browser support for WebGPU: Limited availability.
Supported by: Chrome 144 (Jan 2026), Edge 144 (Jan 2026), and Safari 26 (Sep 2025).
Unsupported in: Firefox.

When `'gpu' in navigator` is false, `requestAdapter()` resolves to `null`, or GPU setup fails, run the same layers on the CPU in the Worker. For larger models, compile the CPU path to WebAssembly with SIMD. The CPU path produces comparable results.

```js
function denseLayerOnCpu(weights, inputVec, biasVec, inputSize, outputSize) {
  const out = new Float32Array(outputSize);
  for (let row = 0; row < outputSize; row++) {
    let sum = biasVec[row];
    for (let col = 0; col < inputSize; col++) sum += weights[row * inputSize + col] * inputVec[col];
    out[row] = Math.max(0, sum);
  }
  return out;
}
```

#### `shader-f16` fallback

When `adapter.features.has('shader-f16')` is false, compile the kernel with `alias wtype = f32;` and upload `f32` data, as shown above.

#### `Float16Array` fallback

Baseline status for Float16Array: Newly available. It's been Baseline since 2025-04-04.
Supported by: Chrome 135 (Apr 2025), Edge 135 (Apr 2025), Firefox 129 (Aug 2024), and Safari 18.2 (Dec 2024).

If your Baseline target doesn't include `Float16Array`, convert `f32` values to 16-bit bit patterns in a `Uint16Array` and upload that instead:

```js
// Converts f32 values to IEEE 754 half-precision bits, padded to a multiple of 4 bytes.
// Truncates the mantissa and flushes values too small for f16 to zero, which is
// acceptable for most GPU data. Unlike Float16Array, NaN becomes Infinity.
function toHalfBits(float32Values, length = float32Values.length + (float32Values.length % 2)) {
  const bits = new Uint16Array(length);
  const u32 = new Uint32Array(new Float32Array(float32Values).buffer);
  for (let i = 0; i < u32.length; i++) {
    const x = u32[i];
    const sign = (x >>> 16) & 0x8000;
    const exp = ((x >>> 23) & 0xff) - 112; // Re-bias the exponent: 127 - 15
    if (exp <= 0) bits[i] = sign; // Too small: signed zero
    else if (exp >= 31) bits[i] = sign | 0x7c00; // Too large: infinity
    else bits[i] = sign | (exp << 10) | ((x >>> 13) & 0x3ff);
  }
  return bits;
}
```

#### Module workers

Baseline status for JavaScript modules in workers: Widely available. It's been Baseline since 2023-06-06.
Supported by: Chrome 80 (Feb 2020), Edge 80 (Feb 2020), Firefox 114 (Jun 2023), and Safari 15 (Sep 2021).

If your Baseline target doesn't include module workers, build the worker as a classic script, for example with your bundler's worker output format, and create it without `{ type: 'module' }`. Inside a classic worker, load dependencies with `importScripts()` instead of `import`.

---


<a id="data-parallel-computation"></a>

## Running parallel computations on the GPU

When an app processes hundreds of thousands of values per step, such as a physics simulation, a matrix multiplication, or a Monte Carlo model, a JavaScript loop blocks rendering, and even Web Workers are limited by the number of CPU cores. WebGPU compute shaders run the same calculation on thousands of GPU threads in parallel.

> [!NOTE]
> To run neural network layers or custom machine learning models, including `f16` storage, see `custom-ml-model-inference` (via `npx -y modern-web-guidance@latest retrieve "custom-ml-model-inference"`).

### Choose where to run the computation

- **WebGPU compute shaders (this guide):** calculations that do a lot of arithmetic per value over large datasets, such as matrix multiplication, N-body or particle simulations, Monte Carlo sampling, or image-sized grids. Results that stay on the GPU between steps benefit the most.
- **A Web Worker, optionally with WebAssembly SIMD:** light per-element work (for example, scaling or normalizing an array), small datasets, or calculations that need the result after every step. Copying data to the GPU and reading it back has a fixed cost that can exceed the time the calculation takes on the CPU.

To decide, measure both paths with realistic data sizes. Keep data on the GPU across iterations, and read back only the values you need.

### Create the GPU device

Request a new adapter each time you create a device, including after device loss: an adapter can create only one device.

- `requestAdapter()` resolves to `null` when no suitable GPU is available. `requestDevice()` can reject, for example when the requested features or limits aren't supported. Treat both cases as "use the fallback".
- Request only the optional features and limits your app uses. A device enforces exactly the limits it was created with, so an app that requests only what it needs gets the same validation errors on every device, instead of depending on the limits of the development machine. Higher limits can also cost performance on some devices.
- Request `shader-f16` only when the app uses `f16` and the adapter supports it. Requesting an unsupported feature makes `requestDevice()` reject.
- The default `maxStorageBufferBindingSize` (128 MiB) and `maxBufferSize` (256 MiB) are enough for most apps. Request larger limits only when your data needs them, and no more than the adapter supports.

```js
const LARGE_BUFFER_BYTES = 1024 * 1024 * 1024; // 1 GiB: set this to the largest buffer your app creates

// Returns null when the GPU path isn't available; use the fallback then.
async function createGpuDevice({ f16 = false, largeBuffers = false } = {}) {
  if (!('gpu' in navigator)) return null;
  try {
    const adapter = await navigator.gpu.requestAdapter(); // New adapter per device
    if (!adapter) return null;
    // Only request what's needed. The device enforces exactly the features and limits it
    // was created with, so exceeding a default limit fails on every device, not only on
    // users' devices with lower limits than the development machine.
    const supportsF16 = f16 && adapter.features.has('shader-f16');
    const requiredLimits = {};
    if (largeBuffers) {
      requiredLimits.maxBufferSize = Math.min(LARGE_BUFFER_BYTES, adapter.limits.maxBufferSize);
      requiredLimits.maxStorageBufferBindingSize =
        Math.min(LARGE_BUFFER_BYTES, adapter.limits.maxStorageBufferBindingSize);
    }
    const device = await adapter.requestDevice({
      requiredFeatures: supportsF16 ? ['shader-f16'] : [],
      requiredLimits,
    });
    return { device, supportsF16 };
  } catch {
    return null;
  }
}
```

If you need more resources, for example to process datasets as large as the GPU allows, request the adapter's maximums instead. Check the resulting `device.limits` before allocating, because the maximums differ between devices:

```js
const device = await adapter.requestDevice({
  requiredLimits: {
    maxBufferSize: adapter.limits.maxBufferSize,
    maxStorageBufferBindingSize: adapter.limits.maxStorageBufferBindingSize,
  },
});
```

This guide uses `f32` data, so it doesn't request `f16`. Request larger buffer limits only when the data doesn't fit in the default 128 MiB storage buffer binding:

```js
const DEFAULT_MAX_BINDING_BYTES = 128 * 1024 * 1024;
const gpu = await createGpuDevice({ largeBuffers: dataByteLength > DEFAULT_MAX_BINDING_BYTES });
```

### Write the compute shader

Each invocation computes one output value. Pass the element count in a uniform buffer, and skip invocations past the end, because the last workgroup is usually partial. This example advances a damped spring by a number of time steps for each element:

```js
const WORKGROUP_SIZE = 64; // Use one constant for the shader and the dispatch

const module = device.createShaderModule({
  code: `
    struct Params { count: u32 };

    @group(0) @binding(0) var<uniform> params: Params;
    @group(0) @binding(1) var<storage, read> inputData: array<f32>;
    @group(0) @binding(2) var<storage, read_write> outputData: array<f32>;

    @compute @workgroup_size(${WORKGROUP_SIZE})
    fn main(@builtin(global_invocation_id) id: vec3u, @builtin(num_workgroups) groups: vec3u) {
      let i = id.x + id.y * groups.x * ${WORKGROUP_SIZE}u; // 2D dispatch, see below
      if (i >= params.count) { return; } // Skip the partial last workgroup
      var x = inputData[i]; // Example: initial spring displacement
      var v = 0.0;
      for (var n = 0; n < 100; n++) {
        v += (-4.0 * x - 0.5 * v) * 0.01;
        x += v * 0.01;
      }
      outputData[i] = x;
    }
  `,
});

const pipeline = await device.createComputePipelineAsync({
  layout: 'auto',
  compute: { module, entryPoint: 'main' },
});
```

Choose the workgroup size:

- **64 for 1D data:** a good starting point. It's a multiple of the 32- or 64-thread execution width of most GPUs, and within the default limits.
- **8×8 or 16×16 for 2D grids**, such as images or matrices: `@workgroup_size(8, 8)`.
- **Tune with measurements.** Memory-bound kernels often run well at 128 or 256; kernels that use `var<workgroup>` shared memory may need smaller workgroups.

Workgroup sizes up to 256 invocations in total (and up to 64 in the z dimension) work on every device without checks, because they're within the default limits. Larger sizes require requesting higher `maxComputeInvocationsPerWorkgroup` and `maxComputeWorkgroupSize*` limits, which not every adapter supports.

A single dispatch dimension allows at most 65,535 workgroups (`maxComputeWorkgroupsPerDimension`), which covers about 4.19 million elements at a workgroup size of 64. A larger 1D dispatch is a validation error. To support any element count, always dispatch in two dimensions, and compute the index from both, as the shader above does:

```js
// Workgroup counts for a 2D dispatch that covers `count` elements.
function workgroupCounts(count) {
  const groups = Math.ceil(count / WORKGROUP_SIZE);
  const groupsX = Math.min(groups, device.limits.maxComputeWorkgroupsPerDimension);
  return [groupsX, Math.ceil(groups / groupsX)];
}
```

### Create buffers once

Create the buffers and the bind group once, when the GPU path starts, and reuse them for every run. A storage buffer can't be mapped for JavaScript to read, because a buffer with `MAP_READ` usage can have no other usage except `COPY_DST`. Create a separate staging buffer to copy the results into:

```js
const bytes = count * 4; // f32 values: always a multiple of 4 bytes
const paramsBuffer = device.createBuffer({ size: 4, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
const inputBuffer = device.createBuffer({ size: bytes, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST });
const outputBuffer = device.createBuffer({ size: bytes, usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_SRC });
const stagingBuffer = device.createBuffer({ size: bytes, usage: GPUBufferUsage.MAP_READ | GPUBufferUsage.COPY_DST });

device.queue.writeBuffer(paramsBuffer, 0, new Uint32Array([count]));

const bindGroup = device.createBindGroup({
  layout: pipeline.getBindGroupLayout(0),
  entries: [
    { binding: 0, resource: { buffer: paramsBuffer } },
    { binding: 1, resource: { buffer: inputBuffer } },
    { binding: 2, resource: { buffer: outputBuffer } },
  ],
});
```

Wrap this setup in error scopes, as shown in [Handle GPU errors and device loss](#handle-gpu-errors-and-device-loss). The buffers and `params.count` are sized for one element count. When the count changes, destroy the old buffers, and create new buffers, a new bind group, and a new `params.count` value.

### Run the computation and read results back

For each run, write the input, dispatch, copy the output to the staging buffer, and map it. `unmap()` detaches the mapped range, so copy or process the values before calling it:

```js
async function runOnGpu(input) {
  device.queue.writeBuffer(inputBuffer, 0, input); // Only the input changes per run
  device.pushErrorScope('validation');
  const encoder = device.createCommandEncoder();
  const pass = encoder.beginComputePass();
  pass.setPipeline(pipeline);
  pass.setBindGroup(0, bindGroup);
  pass.dispatchWorkgroups(...workgroupCounts(input.length)); // groupsX, groupsY
  pass.end();
  encoder.copyBufferToBuffer(outputBuffer, 0, stagingBuffer, 0, input.byteLength);
  device.queue.submit([encoder.finish()]);
  if (await device.popErrorScope()) throw new Error('GPU run failed validation');

  await stagingBuffer.mapAsync(GPUMapMode.READ);
  const result = new Float32Array(stagingBuffer.getMappedRange().slice(0));
  stagingBuffer.unmap();
  return result;
}
```

- **Run one computation at a time per staging buffer.** `mapAsync()` fails while the buffer is already mapped or being mapped. For continuous readback, rotate between two or more staging buffers.
- **Skip readback when you don't need the values on the CPU.** For example, a simulation that renders particles can bind the same storage buffer as vertex data, if you add `GPUBufferUsage.VERTEX` to its usage.
- **Read back only what you need**, such as a summary computed on the GPU, rather than the full array.

### Run the computation off the main thread

Run device creation, uploads, and readback in a dedicated module Worker, so input, scrolling, and rendering stay responsive. WebGPU is available in workers. Create the GPU resources on the first request, and fall back to the CPU when the GPU path isn't available or fails:

```js
// main.js
const worker = new Worker(new URL('./compute-worker.js', import.meta.url), { type: 'module' });
worker.addEventListener('message', ({ data }) => (data.error ? showError(data.error) : showResult(data.result)));
runButton.addEventListener('click', () => {
  const input = readInputValues(); // A new Float32Array for every run
  worker.postMessage({ input }, [input.buffer]); // Transfer instead of copying
});
```

```js
// compute-worker.js
let gpu; // GPU resources (undefined until the first run), or null for the CPU fallback
let queue = Promise.resolve();

self.addEventListener('message', ({ data }) => {
  // Run one computation at a time: the staging buffer can't be mapped twice at once.
  // The catch keeps the queue running after a failed run.
  queue = queue.then(() => compute(data.input)).catch((error) => {
    self.postMessage({ error: error.message });
  });
});

async function compute(input) {
  if (gpu === undefined) {
    gpu = await setUpGpu(input.length); // createGpuDevice(), pipeline, buffers, and bind group, or null
  } else if (gpu && gpu.count !== input.length) {
    gpu.resize(input.length); // New buffers, bind group, and params.count for the new size
  }
  let result = null;
  if (gpu) {
    try {
      result = await gpu.run(input); // runOnGpu() from the previous section
    } catch {
      gpu.device.destroy(); // Release GPU memory, and stop using the GPU path
      gpu = null;
    }
  }
  result ??= computeOnCpu(input); // See "WebGPU fallback"
  self.postMessage({ result }, [result.buffer]);
}
```

### Handle GPU errors and device loss

GPU setup and execution can fail after detection succeeds. Most WebGPU calls don't throw: `createBuffer()`, `createBindGroup()`, encoder commands such as `dispatchWorkgroups()` or `draw()`, and `submit()` report validation and out-of-memory errors to error scopes, or to the device's `uncapturederror` event, and return objects that are silently invalid. An invalid submit is dropped, and `mapAsync()` can still resolve with stale or zeroed data. One exception: `device.queue.writeBuffer()` throws an `OperationError` when the number of bytes to write isn't a multiple of 4, which is why `f16` data needs padding. In each case, switch to the fallback (a CPU implementation for computations, or another renderer for graphics) instead of using the result:

- **Setup fails:** `createGpuDevice()` returns `null`, `createComputePipelineAsync()` or `createRenderPipelineAsync()` rejects, or an error scope around buffer and bind group creation reports an error.
- **Data exceeds the device limits:** buffers larger than `maxBufferSize`, or bindings larger than `maxStorageBufferBindingSize`, produce a validation error. Check sizes before allocating.
- **The GPU runs out of memory:** allocation failures are reported as a `GPUOutOfMemoryError` through an `'out-of-memory'` error scope.
- **A run fails:** wrap each run's `encoder.finish()` and `submit()` in a `'validation'` error scope, because invalid encoder commands are reported when the encoder finishes. Discard the result if the scope reports an error. `mapAsync()` rejects if the device is lost, and `popErrorScope()` then resolves to `null`.
- **An error escapes every scope:** it's reported to the `uncapturederror` event.
- **The device is lost** (driver reset or GPU process crash): `device.lost` resolves. Switch to the fallback, or create a new device with a new adapter.

```js
// Setup: check limits, then capture allocation and validation errors.
const maxBytes = Math.min(device.limits.maxBufferSize, device.limits.maxStorageBufferBindingSize);
if (data.byteLength > maxBytes) return useFallback();

device.pushErrorScope('out-of-memory');
device.pushErrorScope('validation');
const dataBuffer = device.createBuffer({
  size: data.byteLength,
  usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST,
});
const validationError = await device.popErrorScope(); // Scopes pop in reverse order
const oomError = await device.popErrorScope();
if (validationError || oomError) return useFallback();
device.queue.writeBuffer(dataBuffer, 0, data); // Write only to a buffer known to be valid

// Each run: an invalid command buffer is dropped without an exception.
device.pushErrorScope('validation');
device.queue.submit([encoder.finish()]);
if (await device.popErrorScope()) return useFallback();

// Errors outside any error scope, and device loss. One failure can trigger several of
// these (a single invalid pass reports errors from both finish() and submit()), so react
// only while this device is still the active one.
device.addEventListener('uncapturederror', () => {
  if (gpu?.device === device) useFallback();
});
device.lost.then((info) => {
  if (info.reason !== 'destroyed' && gpu?.device === device) useFallback();
});
```

In this snippet, `gpu` holds the active GPU resources after setup succeeds. `useFallback()` switches to the fallback, destroys the device, and sets `gpu` to `null`. Make it safe to call more than once, for example with a flag that records that the fallback is already active.

### Verify before finishing

Test the result. Check each of these, and fix and re-test any that fail:

- **No WebGPU:** with WebGPU unavailable, or with `requestAdapter()` resolving to `null`, the calculation still produces results on the CPU.
- **Correctness:** GPU results match the CPU fallback within floating-point tolerance, including for an element count that isn't a multiple of the workgroup size.
- **Repeated runs:** running the calculation several times works, and reuses the device, pipeline, and buffers.
- **Responsiveness:** the page keeps responding to input while the calculation runs.

### Alternative solutions

Some open-source libraries run data-parallel calculations on the GPU with WebGPU, for example Babylon.js and Three.js (compute shaders inside their rendering engines), TensorFlow.js (tensor and matrix operations), and TypeGPU (typed WebGPU in TypeScript). Choose based on what your project already uses:

- If the app already renders with an engine, use that engine's compute support, so compute and rendering share one device and its buffers.
- If the calculation maps to tensor operations, such as matrix multiplication or element-wise math, a tensor library can be used.

When you use a library, apply the same practices as the native path: check for a non-null adapter, run the work in a Worker, reuse resources across runs, and keep a CPU fallback.

### Fallback strategies

#### WebGPU fallback

Browser support for WebGPU: Limited availability.
Supported by: Chrome 144 (Jan 2026), Edge 144 (Jan 2026), and Safari 26 (Sep 2025).
Unsupported in: Firefox.

When `'gpu' in navigator` is false, `requestAdapter()` resolves to `null`, or GPU setup or a run fails, run the same calculation on the CPU in the Worker. The calculation stays available, more slowly for large datasets. For heavy calculations, compile the CPU path to WebAssembly with SIMD. Results are comparable to the GPU results, but not always bit-identical, because the order and precision of floating-point operations can differ.

```js
function computeOnCpu(input) {
  const output = new Float32Array(input.length);
  for (let i = 0; i < input.length; i++) {
    let x = input[i];
    let v = 0;
    for (let n = 0; n < 100; n++) {
      v += (-4 * x - 0.5 * v) * 0.01;
      x += v * 0.01;
    }
    output[i] = x;
  }
  return output;
}
```

#### Module workers

Baseline status for JavaScript modules in workers: Widely available. It's been Baseline since 2023-06-06.
Supported by: Chrome 80 (Feb 2020), Edge 80 (Feb 2020), Firefox 114 (Jun 2023), and Safari 15 (Sep 2021).

If your Baseline target doesn't include module workers, build the worker as a classic script, for example with your bundler's worker output format, and create it without `{ type: 'module' }`. Inside a classic worker, load dependencies with `importScripts()` instead of `import`.

#### WebAssembly SIMD

Baseline status for Fixed-width SIMD (WebAssembly): Widely available. It's been Baseline since 2023-03-27.
Supported by: Chrome 91 (May 2021), Edge 91 (May 2021), Firefox 89 (Jun 2021), and Safari 16.4 (Mar 2023).

If you compile the CPU fallback to WebAssembly with SIMD and your Baseline target doesn't include it, build a second module without SIMD, and load it when the browser can't validate SIMD instructions:

```js
// A tiny module that uses one SIMD instruction: validation fails without SIMD support.
const simdTest = new Uint8Array([0, 97, 115, 109, 1, 0, 0, 0, 1, 5, 1, 96, 0, 1, 123, 3, 2, 1, 0, 10, 10, 1, 8, 0, 65, 0, 253, 15, 253, 98, 11]);
const wasmUrl = WebAssembly.validate(simdTest) ? 'compute-simd.wasm' : 'compute.wasm';
```

The plain JavaScript loop shown in "WebGPU fallback" is also a valid fallback.

---


<a id="defer-rendering-heavy-content"></a>

## Defer rendering heavy content

Web pages with extensive content—such as infinite scrolls, complex dashboards, or dense articles can suffer from slow initial rendering and sluggish interactions. Modern web technologies allow you to defer the rendering workload for content that is not immediately visible, significantly boosting performance without breaking accessibility or user expectations.

To optimize rendering, you can utilize the CSS `content-visibility` property and the HTML `hidden="until-found"` attribute. While both aid performance, they serve distinct use cases.

### When to use which

| Scenario / Example | Feature Applied | Performance Benefit |
| :--- | :--- | :--- |
| **1. Below the fold** (Delay initial load) | **`content-visibility: auto`** | Browser automatically offloads layout/paint workload until the container scrolls close to view, keeping standard page load speed frictionless. |
| **2. Toggle State** (Fast view switching) | **`content-visibility: hidden`** | Skips layout calculations for hidden divs but preserves style containment state, allowing for instantaneous toggling without structural shifts (superior to `display: none`). |
| **3. Searchable & Deferred** (Collapsible disclosures) | **`hidden="until-found"`** | For detailed instructions on combining rendering performance with find-in-page search accessibility, see `search-hidden-content` (via `npx -y modern-web-guidance@latest retrieve "search-hidden-content"`). |

### How to implement `content-visibility: auto`

#### Choosing off-screen content

**MANDATORY**: You MUST carefully identify which elements receive `content-visibility: auto`.
- **DO** target large, self-contained layout blocks that are strictly **below the initial fold** (e.g., card items in an infinite feed, trailing comments, or bottom-heavy layout sections).
- **DO NOT** apply this property to elements within the initial, above-the-fold viewport. Doing so forces the browser to evaluate visibility boundaries before rendering, which paradoxically delays critical page load performance.
- **DO** target elements with deep or complex internal DOM structures to maximize rendering cost savings.

#### Implementation steps

1. **MANDATORY**: Identify heavy sections that are confirmed to be off-screen on initial load.
2. **MANDATORY**: Apply `content-visibility: auto` to each of these off-screen elements.
3. **MANDATORY**: Provide an estimated layout structure size using `contain-intrinsic-size` on each element.

#### How to use `contain-intrinsic-size`

**MANDATORY**: You MUST pair `content-visibility: auto` with `contain-intrinsic-size`. Failure to do so forces the browser to collapse the element to a 0px height when off-screen, causing severe layout shifting and scrollbar jumping as the user scrolls.

The `contain-intrinsic-size` CSS shorthand property acts as a placeholder dimension. Using the `auto` keyword enables the browser to "remember" the exact size once the element is finally rendered, using that calculated size over the placeholder if the element goes off-screen again.

#### Example code

```css
/* DO ONLY apply this class to items OUTSIDE the initial layout viewport */
.heavy-section-deferred {
  /* MANDATORY: Skips rendering calculations when off-screen */
  content-visibility: auto;
  
  /* Mandatory: Provide an estimated size to prevent layouts shifts.
    - 'auto' is optional and enables the browser to remember the actual size
      once rendered. It must be paired with a <length> value to be used for
      the first render.
    - 'none' tells the browser not to apply any intrinsic width to this element.
      It can be used for either the height or the width value.
    - '150px' is the estimated height of this element. This can be any valid
      CSS <length> value.
   */
  contain-intrinsic-size: auto none auto 150px; 
}
```

### How to implement `content-visibility: hidden`

1. **Identify heavy sections:** Locate layout blocks that are initially hidden (e.g., extra rows in a large data table).
2. **Apply CSS:** Add `content-visibility: hidden` to the element.
3. **Reveal the element:** When the element should be revealed, change the `content-visibility` property to `visible` or `auto`.

#### Example code

```css
.cached-view {
  /* Hides content but caches rendering state */
  content-visibility: hidden;
}

.cached-view.is-active {
  content-visibility: visible;
}
```

Because `content-visibility: hidden` excludes the element and its children from the accessibility tree and find-in-page search, **DO NOT** use it if the content must remain discoverable while hidden. If you need hidden content to remain searchable via native Find-in-page, use `hidden="until-found"` as described in `search-hidden-content` (via `npx -y modern-web-guidance@latest retrieve "search-hidden-content"`).

### Best Practices

- **DO** use `contain-intrinsic-size` with `content-visibility: auto`. Failure to do so forces height recalculations on scroll, causing viewport layout jumping or visual glitches.
- **DO NOT** apply `content-visibility: auto` to elements inside the initial fold viewport, as this delays critical page rendering.
- **MANDATORY Accessibility Verification**: When applying `content-visibility: auto`, you MUST verify sequential keyboard reachability. In certain assistive technology configurations, off-screen nodes utilizing `content-visibility: auto` may be excluded from the accessibility tree or sequential navigation routes until focus is forcibly moved inside them. Test linear navigation across off-screen boundaries using keyboard alone.

### Fallback strategies

#### `content-visibility` fallback

Baseline status for content-visibility: Newly available. It's been Baseline since 2025-09-15.
Supported by: Chrome 108 (Nov 2022), Edge 108 (Dec 2022), Firefox 130 (Sep 2024), and Safari 26 (Sep 2025).

When `content-visibility` is not supported it will be ignored by the browser. In most cases `content-visibility: auto` will not need a fallback, though without it performance gains will be lost. An unsupported browser will leave `content-visibility: hidden` elements completely visible. Use feature detection to implement a fallback.

```css
/* Default for everyone */
.inactive {
  display: none;
}

/* Modern Browsers only */
@supports (content-visibility: hidden) {
 .inactive {
    display: block; /* Turn the layout box back on */
    content-visibility: hidden;
  }
}
```

---


<a id="defer-work-until-scroll-ends"></a>

## Defer Work Until Scroll Ends

Scrolling on the web should be smooth and responsive. Executing heavy tasks—such as layout recalculations, analytics data beacons tracking, or dynamic DOM updates—during scrolling can saturate the main thread, resulting in dropped frames and layout thrashing.

Historically, developers have relied on debouncing the `scroll` event using `setTimeout()` to guess when a scroll is finished. However, these debounced functions are notoriously unreliable. They may trigger while the user’s is still scrolling.

The `scrollend` event offers a highly reliable, performance-driven solution. The browser fires a `scrollend` event exactly when a scroll has rested, all transitions are finished, and a touch gesture has been released.

### How to Implement

To implement a defer-work pattern:

1. **Set Up a Scrollable Container**: Create a container with `overflow: auto` or `overflow: scroll`.
2. **Listen for `scroll` events**: Only use this listener for basic dynamic metrics or informative layout styling. Do not execute heavy work here.
3. **Listen for `scrollend` events**: Register a `scrollend` callback on the scroll container or the document itself.
4. **Execute Expensive work in the callback**: This is where it's safe to fetch dynamic content or trigger comprehensive DOM layouts.

### Example Code

```css
.scroll-container {
  height: 300px;
  overflow-y: auto;
}
```

```javascript
const scroller = document.querySelector('.scroll-container');

// 1. Informative feedback during scroll
scroller.addEventListener('scroll', () => {
  // Avoid dynamic heavier data updates here
  console.log('Scrolling dynamically... updates deferred');
});

// 2. Safe callback when scrolling rests
scroller.addEventListener('scrollend', () => {
  // Run layout recalculations or analytical beacons updates here
  const currentVisibleSection = findMostVisibleSection(scroller);
  fetchAdditionalData(currentVisibleSection);
});
```

### Strategic Implementation & Best Practices

- **DO** use `scrollend` instead of debounced `scroll` events when firing layout data beacons or fetching new content dynamically. 
- **DO** consider pairing this with `scrollSnapChange` or `scrollSnapChanging` snap interactions if you're building carousels or testimonial galleries slides.
- **DO NOT** bundle layout-dependent dynamic updates inside dynamic visual scroll callbacks.
- **DO** consider that visual viewport zooming and scrolling triggers the `scrollend` event correctly.

### Fallback Strategy

Baseline status for scrollend: Newly available. It's been Baseline since 2025-12-12.
Supported by: Chrome 114 (May 2023), Edge 114 (Jun 2023), Firefox 109 (Jan 2023), and Safari 26.2 (Dec 2025).

For unsupported browsers, fall back to a debounced `scroll` event with `setTimeout` to dispatch a custom `scrollend` event.

```javascript
function initializeDemo() {
  const scroller = document.querySelector('#scroller');
  scroller.addEventListener('scrollend', () => {
    // Safe execution
  });
}

if ('onscrollend' in window) {
  initializeDemo();
} else {
  initializeDemo();
  const scroller = document.querySelector('#scroller');
  scroller.addEventListener('scroll', () => {
    clearTimeout(window.scrollendtimer);
    window.scrollendtimer = setTimeout(() => {
      scroller.dispatchEvent(new CustomEvent('scrollend'));
    }, 100);
  });
}
```

---


<a id="deliver-optimized-decorative-images"></a>

## Deliver Optimized Decorative Images

Delivering optimized decorative images via CSS improves perceived performance without sacrificing visual quality. By using the `image-set()` CSS function, you can provide the browser with multiple options for a single background or mask image. You can specify modern formats (like AVIF or WebP) alongside different resolutions (like `1x` and `2x`). The browser will dynamically select the smallest compatible image that provides the appropriate pixel density for the user's device.

**CAUTION**: If the image is likely to be the Largest Contentful Paint (LCP) element (e.g., a large hero banner), be aware that images referenced in CSS via image-set() are not discoverable by the browser's preload scanner. This can significantly delay image loading and harm LCP. For LCP candidates, consider using a standard HTML `<img>` or `<picture>` tag instead or alternatively, preloading the image as well using `<link rel=preload>` option with a `media` attribute.

#### Implementation

The `image-set()` function is used anywhere CSS expects an `<image>` value, most commonly in `background-image`, `content`, or `mask-image`. Note that while providing both the image format via `type()` and the resolution (like `1x` or `2x`) yields the best results, both of these arguments are optional. 

```css
.gallery-item {
  /* Provide multiple resolutions and formats using image-set() */
  /* MANDATORY: Always order your formats from most optimized (AVIF) to least optimized (JPEG/PNG). 
     The browser will stop at the first supported format. */
  background-image: image-set(
    url("gallery.avif") type("image/avif") 1x,
    url("gallery-2x.avif") type("image/avif") 2x,
    url("gallery.webp") type("image/webp") 1x,
    url("gallery-2x.webp") type("image/webp") 2x,
    url("gallery.jpg") type("image/jpeg") 1x,
    url("gallery-2x.jpg") type("image/jpeg") 2x
  );
  
  /* Standard decorative properties */
  background-size: cover;
  background-position: center;
}
```

#### Fallback strategies

Baseline status for image-set(): Widely available. It's been Baseline since 2023-09-18.
Supported by: Chrome 113 (May 2023), Edge 113 (May 2023), Firefox 89 (Jun 2021), and Safari 17 (Sep 2023).

For older browsers that do not support the `image-set()` function, you **MUST** provide a standard image declaration *before* the `image-set()` rule. This progressive enhancement strategy relies on CSS's cascading nature: unsupported rules are ignored.

```css
.gallery-item {
  /* MANDATORY: Fallback for browsers that do not support image-set() */
  background-image: url("gallery.jpg");
  
  /* Modern browsers will apply this and override the fallback */
  background-image: image-set(
    url("gallery.avif") type("image/avif") 1x,
    url("gallery-2x.avif") type("image/avif") 2x,
    url("gallery.jpg") type("image/jpeg") 1x,
    url("gallery-2x.jpg") type("image/jpeg") 2x
  );
}
```

---


<a id="deprioritize-background-fetches"></a>

## Deprioritize background fetches

When a page performs multiple simultaneous network requests, they often compete for the same bandwidth. Non-critical data such as analytics, logging, or background synchronization should be deprioritized so that user-initiated or critical data fetches can complete more quickly.

### How to implement

1. **Identify background requests**: Determine which `fetch()` calls are for non-essential data that doesn't impact the immediate user experience.
2. **Apply fetch priority**: Add the `priority: 'low'` option to the `fetch()` initialization object.

### Example code

```javascript
// Use high priority (default) for critical UI updates
const criticalData = await fetch('/api/data');

// Explicitly deprioritize background analytics
fetch('/api/analytics', {
  method: 'POST',
  body: JSON.stringify(eventData),
  // Lower the priority to prevent network contention
  priority: 'low'
});
```

### Best practices

- **DO** use `priority: 'low'` for analytics, beacons, or telemetry data that isn't required for the current view.
- **DO** use `priority: 'low'` for "prefetching" data that the user *might* need later, ensuring it doesn't slow down what they need *now*.
- **DO NOT** use `priority: 'low'` for fetches that are critical to the user experience.
- **DO NOT** use the deprecated `importance` key in the fetch options object. The correct key is `priority`.

### Fallback strategy

Baseline status for Fetch priority: Newly available. It's been Baseline since 2024-10-29.
Supported by: Chrome 103 (Jun 2022), Edge 103 (Jun 2022), Firefox 132 (Oct 2024), and Safari 17.2 (Dec 2023).

The `priority` option in the Fetch API is a progressive enhancement. Browsers that do not support it will ignore the option and treat the request with default priority. No explicit feature detection or fallback logic is required for basic usage.

---


<a id="detect-initial-visibility-state"></a>

## Detect Initial Visibility State

Determining if a page was initially loaded in the background (e.g., opened in a new background tab) is critical for accurate performance monitoring. Pages loaded in the background often have delayed rendering and longer metric times (like First Contentful Paint). Identifying these pages allows you to filter them out of performance analytics to avoid skewed data.

The most accurate way to measure this is by using the `VisibilityStateEntry` API, which reliably records visibility changes on the browser's performance timeline, regardless of when your script actually executes.

#### Detecting initial visibility and background time

MANDATORY: Use `performance.getEntriesByType('visibility-state')` to access the exact visibility history. Do not rely solely on checking `document.visibilityState` at execution time, as it is susceptible to race conditions.

```javascript
/**
 * Accurately determines visibility state history using the Performance API.
 */
function getVisibilityInfo() {
  // Retrieve VisibilityStateEntry members:
  const entries = performance.getEntriesByType('visibility-state');
  
  if (entries.length > 0) {
    const firstEntry = entries[0];
    
    // If the first performance entry for visibility is 'hidden',
    // the page was loaded in the background.
    const initiallyBackgrounded = firstEntry.name === 'hidden';
    
    // Find the precise, high-resolution timestamp of when the page 
    // was first backgrounded.
    let timeBackgrounded = null;
    for (const entry of entries) {
      if (entry.name === 'hidden') {
        // entry.startTime is used because it provides the exact browser 
        // timestamp of the visibility change, which is required for precision
        timeBackgrounded = entry.startTime;
        break;
      }
    }

    return {
      initiallyBackgrounded,
      timeBackgrounded
    };
  }
}
```

#### Fallback strategies

Browser support for Page visibility state performance entries: Limited availability.
Supported by: Chrome 115 (Jul 2023) and Edge 115 (Jul 2023).
Unsupported in: Firefox and Safari.

For unsupported environments, you may fall back to checking the `document.visibilityState` property or listening for the `visibilitychange` event.

**MANDATORY:** You must understand that this fallback approach is often **highly inaccurate for determining initial background state**. Because scripts can load and execute asynchronously, a page could be opened in a background tab and then foregrounded by the user *before* your script has finished downloading and executing. When your script finally runs, `document.visibilityState` will synchronously read as `'visible'`, and you will incorrectly assume the page was loaded in the foreground, completely missing its initial hidden state. Furthermore, the fallback timestamp lacks the internal precision of the Performance API. If precision is a high priority, do not use the fallback.

```javascript
/**
 * Fallback implementation using document.visibilityState.
 * This approach is prone to race conditions if the script loads asynchronously.
 */
function getFallbackVisibilityInfo() {
  // Check the state exactly when this script executes.
  // This will fail to detect an initial background state if the user 
  // foregrounded the page before this script executed.
  let initiallyBackgrounded = document.visibilityState === 'hidden';
  
  // If it's hidden now, we approximate that it was hidden from load (time 0).
  let timeBackgrounded = initiallyBackgrounded ? 0 : null;

  // Listen for future visibility changes to capture if it is backgrounded later.
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'hidden' && timeBackgrounded === null) {
      // performance.now() is used here as a fallback, but it only gives 
      // us the time the event listener fired, not the precise internal 
      // browser time the visibility actually changed.
      timeBackgrounded = performance.now();
    }
  });

  return {
    get initiallyBackgrounded() { return initiallyBackgrounded; },
    get timeBackgrounded() { return timeBackgrounded; }
  };
}

// Modern implementation using VisibilityStateEntry API.
function getVisibilityInfo() {
  // Code omitted here would be the same modern
  // implementation shown earlier in this guide
  // ...
}

// DO: Detect if the VisibilityStateEntry API is available
if ('VisibilityStateEntry' in window) {
  // DO: If VisibilityStateEntry is available, use it first:
  getVisibilityInfo();
} else {
  // DO: If VisibilityStateEntry is unavailable, fall back to `document.visibilityState`:
  getFallbackVisibilityInfo();
}
```

---


<a id="efficient-background-processing"></a>

## Efficient Background Processing

Pause heavy background tasks when a component is not being rendered by the browser to conserve system resources and battery life.

### Overview

The `content-visibility: auto` property allows the browser to skip rendering calculations for elements that are far outside the viewport. When the browser decides to skip or resume rendering for an element, it fires the `contentvisibilityautostatechange` event on that element.

By listening to this event, you can pause expensive operations like `<canvas>` animations, WebGL rendering, or high-frequency WebSocket data polling when they are not needed, and resume them just-in-time when the browser prepares to display the content.

#### `contentvisibilityautostatechange` vs. `IntersectionObserver`

It is important to understand when to use which API:

*   **Use `IntersectionObserver` for application logic** tied to the exact visual visibility of an element in the viewport (e.g., lazy-loading data, infinite scroll triggers).
*   **Use `contentvisibilityautostatechange` for rendering-heavy work** (like complex canvas updates or heavy DOM mutations). This event ties directly to the browser's internal rendering lifecycle. The browser often starts rendering an element before it actually appears on screen (the pre-render margin). This event tells you when that happens, ensuring your content is ready to be seen.

### Implementation

#### 1. Apply CSS Content Visibility

Set `content-visibility: auto` on the heavy container and provide a placeholder size to prevent scrollbar jumping.

```css
.heavy-component {
  /* Defer rendering work when off-screen */
  content-visibility: auto;
  
  /* Mandatory: Provide a placeholder size to prevent layouts shifts.
    - 'auto' is optional and enables the browser to remember the actual size
      once rendered. It must be paired with a <length> value to be used for
      the first render.
    - 'none' tells the browser not to apply any intrinsic width to this element.
      It can be used for either the height or the width value.
    - '500px' is the estimated height of this element. This can be any valid
      CSS <length> value. Replace it with the expected height of your
      component.
   */
  contain-intrinsic-size: auto none auto 500px;
}
```

#### 2. Listen for State Changes

Add an event listener for `contentvisibilityautostatechange` to pause or resume background tasks.

> [!IMPORTANT]
> The `contentvisibilityautostatechange` event does not bubble in some browser implementations. To handle this event reliably, you must either:
>
> - Attach the event listener directly to the element that has `content-visibility: auto` applied.
> - Use a capturing event listener (`{ capture: true }`) if you are delegating events to a parent container.

```javascript
const component = document.querySelector('.heavy-component');

// Option 1: Direct listener (recommended)
component.addEventListener('contentvisibilityautostatechange', (event) => {
  if (event.skipped) {
    // The browser skipped rendering this content.
    // DO NOT perform heavy mutations or animation loops here.
    stopSimulation();
    pauseWebSocketPolling();
  } else {
    // The browser is about to render the content.
    // Resume your work so it is ready when visible.
    startSimulation();
    resumeWebSocketPolling();
  }
});

// Option 2: Capturing listener for event delegation
document.addEventListener('contentvisibilityautostatechange', (event) => {
  if (event.target.matches('.heavy-component')) {
    if (event.skipped) {
      stopSimulation();
    } else {
      startSimulation();
    }
  }
}, { capture: true });
```

#### Fallback strategies

Baseline status for content-visibility: Newly available. It's been Baseline since 2025-09-15.
Supported by: Chrome 108 (Nov 2022), Edge 108 (Dec 2022), Firefox 130 (Sep 2024), and Safari 26 (Sep 2025).

The `content-visibility` property and the associated `contentvisibilityautostatechange` event are progressive enhancements. In browsers that do not support them:
*   The CSS property is ignored, and the content is rendered normally.
*   The event never fires, so background tasks will continue to run as they normally would without optimization.

If you must support pausing tasks on older browsers, you can fallback to using `IntersectionObserver` as a rough approximation. This helps save battery and CPU on older devices too.

```javascript
// Fallback using IntersectionObserver for older browsers
const target = document.getElementById('target-container');

// Check if content-visibility is supported
const isSupported = 'contentVisibility' in document.documentElement.style;

if (!isSupported) {
  const observer = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        // The element is close to the screen. Start work!
        startSimulation();
      } else {
        // The element is far away. Pause work!
        stopSimulation();
      }
    });
  }, {
    // Use rootMargin to start rendering before it hits the screen
    rootMargin: '200px'
  });

  observer.observe(target);
}
```

---


<a id="faster-spa-view-transitions"></a>

## Faster SPA View Transitions via State Caching

Enable instant navigation between views in a Single-Page Application (SPA) by caching the rendered state of inactive views instead of destroying them.

### Overview

Traditionally, when a user navigates between tabs or views in an SPA, developers either destroy the old view or hide it using `display: none`. Both approaches require the browser to recreate or recalculate the full layout and paint when the user returns to that view.

By using `content-visibility: hidden` on inactive views, the browser removes the element’s contents from the layout flow and stops painting it, but *retains* its cached rendering state in memory. When the user switches back, the view restores nearly instantly.

#### The CPU vs. RAM Trade-off

While this approach offers massive performance benefits, it introduces a specific trade-off that you must manage carefully:

*   **CPU Savings:** Massive. The browser completely skips layout and paint passes for hidden views.
*   **RAM Cost:** High. The browser keeps all DOM nodes, event listeners, and state for the hidden view in memory.

##### When This Trade-off Becomes Dangerous

*   **DO** use this strategy for simple applications with a small, predictable number of views (e.g., a 3-to-5 tabbed interface).
*   **DO NOT** unconditionally cache every view in highly dynamic applications that generate dozens of unique reports or use infinite dynamic routes. Doing so will eventually cause severe memory bloat and may crash the browser on low-end devices.
*   **MANDATORY:** If your application is highly dynamic, you MUST implement an **eviction strategy** (like a Least Recently Used cache) to destroy old views when a memory threshold is reached.

### Implementation

#### 1. Configure View Containers

Set `content-visibility: hidden` on views that are not currently active.

> [!NOTE]
> The `content-visibility: hidden` property hides an element's *contents*, but the element itself remains styled and visible. Its background, borders, padding, and margins will still be painted by the browser.

```css
.spa-view.inactive {
  /* MANDATORY: Use hidden to cache the rendering state of inactive views */
  content-visibility: hidden;
  
  /* Optional: Prevent hidden views from taking up physical space in layout flow */
  position: absolute;
}
```

#### 2. Manage Focus

When swapping views, ensure you manage keyboard focus correctly to preserve accessibility. Use the `inert` attribute to ensure interface elements in the hidden content are not included in the keyboard tab order.

```javascript
function switchToView(viewId) {
  // Hide all views
  document.querySelectorAll('.spa-view').forEach(view => {
    view.classList.add('inactive');
    view.setAttribute('aria-hidden', 'true');
    view.setAttribute('inert', 'inert');
  });
  
  // Show the target view
  const activeView = document.getElementById(viewId);
  activeView.classList.remove('inactive');
  activeView.setAttribute('aria-hidden', 'false');
  activeView.removeAttribute('inert');
  
  // MANDATORY: Move focus to the new view to ensure a logical tab-order
  activeView.focus();
}
```

#### Fallback strategies

Baseline status for content-visibility: Newly available. It's been Baseline since 2025-09-15.
Supported by: Chrome 108 (Nov 2022), Edge 108 (Dec 2022), Firefox 130 (Sep 2024), and Safari 26 (Sep 2025).

The `content-visibility` property degrades gracefully. In browsers that do not support it:
*   The property is ignored.
*   To prevent fallback browsers from rendering all views simultaneously, you should provide a fallback to `display: none` in your CSS:

```css
@supports not (content-visibility: hidden) {
  .spa-view.inactive {
    display: none;
  }
}
```

---


<a id="flicker-free-client-side-ab-testing"></a>

## Flicker-Free Client-Side A/B Testing

### The Problem

Client-side A/B testing tools work by loading a script that modifies the DOM after the browser has already begun constructing the page. Without intervention, the user briefly sees the original content before it flickers or flashes to the experiment variant. Testing platforms have historically worked around this with "anti-flicker snippets" that hide the entire page with `opacity: 0` until the experiment script finishes or an arbitrary timeout (typically 4 seconds) elapses. This approach sacrifices progressive rendering, allows accidental clicks on invisible content, and introduces unnecessary paint cycles.

### The Solution

The `blocking=render` attribute allows a `<script>` or `<link>` element placed in the `<head>` to block rendering—but not parsing—until the resource has been fetched and executed. This gives experimentation scripts the same render-blocking behavior that stylesheets have by default, ensuring the browser never paints the page until the experiment variant has been applied. No opacity hacks, no arbitrary timeouts, and no flicker.

#### Implementation Strategy

1. **MANDATORY:** Place the experimentation script in the document `<head>` and add `blocking="render"`.
2. **MANDATORY:** Ensure the script either has `type="module"` (preferred for inline scripts) or `async` (preferred for external scripts with a `src` value).
3. **DO** keep the experimentation script small and fast. Because rendering is blocked until the script executes, a large or slow script directly delays first paint.
4. **DO NOT** use `blocking="render"` on scripts that do not need to run before first paint. It is intended only for scripts whose output must be visible in the initial render.
5. **DO NOT** apply `blocking="render"` to scripts outside the `<head>`. Only scripts in the `<head>` can block rendering.

### Implementation Guide

#### Basic Setup

MANDATORY: Load the experimentation script with both `async` and `blocking="render"`. The `async` attribute ensures the script does not block HTML parsing (the browser continues building the DOM while fetching the script). The `blocking="render"` attribute ensures the browser does not paint anything until the script has executed.

```html
<head>
  <!--
    MANDATORY: Both `async` and `blocking="render"` are required.
    - `async`: Prevents parser-blocking, so the DOM is built in parallel.
    - `blocking="render"`: Holds rendering until the script executes,
      ensuring experiment changes are applied before the user sees anything.
  -->
  <script
    src="https://cdn.example.com/experiment-sdk.js"
    async
    blocking="render"
  ></script>
</head>
```

#### Loading Experiment-Specific Styles

If the experiment requires a variant stylesheet, use `blocking="render"` on the `<link>` element. Stylesheets in the `<head>` already block rendering by default, but dynamically injected stylesheets or those added via script do not. Use `blocking="render"` explicitly when the stylesheet is added dynamically or when you want to be explicit about the intent.

```html
<head>
  <!--
    DO: Use blocking="render" on experiment stylesheets that are
    dynamically inserted or conditionally loaded by the experiment SDK.
    This ensures variant styles are applied before first paint.
  -->
  <link
    rel="stylesheet"
    href="https://cdn.example.com/experiment-variant-b.css"
    blocking="render"
  >
</head>
```

#### Inline Experiment Script

If the experiment logic is lightweight enough to inline, use an inline module script with `blocking="render"`. This is useful when the experiment logic fetches a configuration and applies DOM changes directly.

```html
<head>
  <!--
    DO: Use an inline module script when the experiment logic is small.
    Module scripts are deferred by default (non-parser-blocking),
    and blocking="render" ensures rendering waits for execution.
  -->
  <script type="module" blocking="render">
    // Fetch the experiment configuration from your testing platform.
    const config = await fetch('/api/experiment?id=homepage-cta')
      .then(res => res.json());

    // Apply the variant by setting a data attribute on <html>.
    // CSS rules keyed to this attribute will style the variant.
    document.documentElement.dataset.variant = config.variant;
  </script>

  <style>
    /* Default styles (control group) */
    .cta-button {
      background-color: blue;
    }

    /* Variant B styles, activated by the data attribute */
    [data-variant="b"] .cta-button {
      background-color: green;
    }
  </style>
</head>
```

### Best Practices

- **MANDATORY:** The experimentation script MUST execute quickly. A slow script delays all rendering. Set a performance budget (e.g., under 100ms execution time) for the render-blocking script.
- **DO** split heavy experiment logic from the render-blocking script. Load a small, render-blocking stub that applies the variant, then load heavier tracking or analytics scripts separately with `async` or `defer` (without `blocking="render"`).
- **DO** use a data attribute on `<html>` or `<body>` to signal the active variant, and use CSS selectors keyed to that attribute for variant styling. This avoids direct DOM manipulation in the render-blocking script.
- **DO NOT** use `blocking="render"` on analytics, tracking, or other non-visual scripts. Only scripts that must change what the user sees on first paint should block rendering.
- **DO NOT** combine `blocking="render"` with legacy anti-flicker snippets. They solve the same problem; using both creates unnecessary delays.

### Fallback Strategies

Browser support for blocking="render": Limited availability.
Supported by: Chrome 105 (Sep 2022), Edge 105 (Sep 2022), and Safari 18.2 (Dec 2024).
Unsupported in: Firefox.

The `blocking` attribute is not supported in all browsers. In browsers that do not support it, the attribute is ignored and the script loads with its default behavior (`async` in the examples above), which may result in flicker. A fallback is required to prevent flicker in unsupported browsers.

#### Fallback: Anti-Flicker Snippet

DO: Use a lightweight anti-flicker snippet as a fallback only when `blocking="render"` is not supported. Feature-detect support and skip the fallback in browsers that handle it natively.

```html
<head>
  <!--
    DO: Load the experiment script with blocking="render" for
    browsers that support it. This is the preferred approach.
  -->
  <script
    src="https://cdn.example.com/experiment-sdk.js"
    async
    blocking="render"
  ></script>

  <script>
    // DO: Only apply the anti-flicker fallback in browsers
    // that do not support blocking="render".
    if (!Object.hasOwn(HTMLScriptElement.prototype, 'blocking')) {
      // Hide the page until the experiment script runs.
      document.documentElement.classList.add('ab-loading');

      // DO: Set a timeout to reveal the page if the experiment
      // script takes too long. This prevents an indefinitely
      // blank page on slow connections. Adjust the timeout
      // to match your experiment SDK's expected load time.
      setTimeout(() => {
        document.documentElement.classList.remove('ab-loading');
      }, 4000);
    }
  </script>

  <style>
    /*
      DO: Use opacity to hide content during experiment loading.
      This is only applied when blocking="render" is unsupported.
    */
    .ab-loading {
      opacity: 0 !important;
    }
  </style>
</head>
```

```javascript
// DO: In your experiment SDK's initialization callback,
// remove the fallback class to reveal the page.
function onExperimentReady() {
  document.documentElement.classList.remove('ab-loading');
}
```

### Other Considerations

1. **Performance Impact**: `blocking="render"` trades first-paint speed for visual correctness. Monitor Largest Contentful Paint (LCP) and First Contentful Paint (FCP) to ensure the experimentation script is not adding excessive delay.
2. **Third-Party Script Reliability**: If the experiment SDK is hosted on a third-party CDN, a CDN outage could block rendering entirely. The browser applies its own timeout heuristics (which may be longer than 4 seconds), but there is no developer-controlled timeout for `blocking="render"`. Ensure the third-party provider has strong uptime guarantees.
3. **Server-Side Alternatives**: For performance-critical pages, consider server-side A/B testing (where the server renders the correct variant directly) instead of client-side testing. Server-side approaches eliminate flicker entirely without any render-blocking cost. Use client-side `blocking="render"` only when server-side testing is not feasible.

---


<a id="full-session-analytics"></a>

## Reliably measure full-session analytics and telemetry

To reliably track analytics, Core Web Vitals, and telemetry data that covers the entirety of a user's visit to a web page (not just until page load), use the `fetchLater()` API.

The `fetchLater()` API is the most reliably way to send data to a server in cases where a response is not required and delivery timing is not urgent, which applies to data such as user analytics, telemetry, error tracking, and performance metrics like Core Web Vitals.

Older technique like creating an `<img>` pixel in an `unload` event listener are notoriously unreliably (especially on mobile) and can negatively impact performance (by making pages ineligible for bfcache).

### How to implement

1. **Schedule the request:** As soon as relevant data is available, call `fetchLater()` with your data payload. This queues the data to be sent later.

2. **Update the payload as needed:** If the user generates more data or the state changes, abort the previously scheduled request and call `fetchLater()` again with the fully updated snapshot.

3. **Let the browser handle the rest:** When the user navigates away or closes the tab, the browser will reliably send the payload from your most recent `fetchLater()` call.

### Example code

This code measures the session duration of a user's visit to a page using `fetchLater()` to queue a new beacon every 10 seconds with the updated session duration.

```javascript
const ANALYTICS_ENDPOINT = '/path/to/analytics/endpoint';

const sessionData = {
  duration: 0,
  id: crypto.randomUUID(),
};

let fetchLaterController = null;

function queueBeacon() {
  // Abort any pending beacons before creating a new one.
  if (fetchLaterController) {
    fetchLaterController.abort();
  }
  fetchLaterController = new AbortController();

  // Update session duration to the current page time.
  sessionData.duration = performance.now();

  // Schedule a fetch for the data payload to be sent later.
  // IMPORTANT: wrap the call in a try/catch to handle quota errors.
  try {
    fetchLater(ANALYTICS_ENDPOINT, {
      method: 'POST',
      headers: {'content-type': 'application/json'},
      body: JSON.stringify(sessionData),
      signal: fetchLaterController.signal,
    });
  } catch (error) {
    // Handle errors as needed.
  }
}

// Update the session data and queue a new beacon every 10 seconds.
setInterval(queueBeacon, 10000);
```

### Best Practices

- **DO** use `fetchLater()` to send data to a server in any situation where a response is not necessary, and it's not critical that the data is sent immediately.
- **DO** use an `AbortController` to cancel the pending fetch in cases where the data may need to be updated before the user leaves the page
- **DO** minimum the payload size to avoid exceeding the quota (currently roughly 64KB per origin).
- **DO** wrap calls to `fetchLater()` in a `try/catch` to handle quota errors.
- **DO** feature detect the presence of `fetchLater()` on `globalThis` and implement a fallback strategy for browsers that don't support the API.
- **DO NOT** use a `ReadableStream` object for the request body, as that will error.

### Browser support and fallback strategies

Browser support for fetchLater: Limited availability.
Supported by: Chrome 135 (Apr 2025) and Edge 135 (Apr 2025).
Unsupported in: Firefox and Safari.

A fallback strategy is required if `fetchLater()` doesn't meet your Baseline target. However, given the improved reliability and performance benefits of this API, `fetchLater()` should be used if the browser supports it.

The recommended fallback strategy is to use the polyfill below, which internally handles unsupporting browsers using `fetch()` with `keepalive` or `navigator.sendBeacon()`. Your own code MUST call `fetchLater()` directly — never call `fetch()`, `sendBeacon()`, or other beacon APIs yourself.

#### `fetchLater()` polyfill

Use the following minimal `fetchLater()` polyfill, which implements the API as closely as possible in unsupporting browsers.

The only notable behavior difference with this polyfill is that it uses `visibilitychange` to detect when the user leaves, rather than relying on the browser's native unload handling. This is an internal implementation detail — your code does not need to listen for `visibilitychange` or any other page lifecycle events. Just call `fetchLater()` and the polyfill handles delivery.

```js
globalThis.fetchLater ??= function fetchLater(url, init = {}) {
  let timeoutHandle;
  let activated = false;

  function sendNow() {
    if (!(init.signal && init.signal.aborted)) {
      // Use fetch keepalive if the browser supports it or if custom fetch
      // parameters are specified (e.g. custom headers or methods).
      // Otherwise fall back to `navigator.sendBeacon()`.
      if (
        'keepalive' in Request.prototype ||
        init.method !== 'POST' ||
        init.headers
      ) {
        fetch(url, Object.assign({}, init, {keepalive: true}));
        activated = true;
      } else {
        activated = navigator.sendBeacon(url, init.body);
      }
    }
    destroy();
  }

  function destroy() {
    document.removeEventListener('visibilitychange', sendNow);
    clearTimeout(timeoutHandle);
  }

  if (document.visibilityState === 'hidden') {
    // If the beacon was created while the page is already hidden, send data
    // ASAP but wait until the next microtask to allow all sync code to run.
    queueMicrotask(sendNow);
  } else {
    document.addEventListener('visibilitychange', sendNow);

    if (typeof init.activateAfter === 'number' && init.activateAfter >= 0) {
      timeoutHandle = setTimeout(sendNow, init.activateAfter);
    }
  }

  if (init.signal) {
    init.signal.addEventListener('abort', destroy);
  }

  return {
    get activated() {
      return activated;
    },
  };
};
```

---


<a id="identify-heavy-scripts"></a>

## Identify heavy-running JavaScript

Heavy-running JavaScript can have a detrimental effect on both page load performance and interactivity. Modern web applications are more heavily reliant on JavaScript than ever before, from multiple sources. These include the application code itself (and the framework code it relies on), as well as third-party scripts that add functionality like chat widgets and video players. Behind-the-scenes analytics and marketing scripts are also common contributors that are all too easy to forget.

Identifying root causes of an unresponsive web page can be tricky with certain expertise required to run web performance tracing or profiling and how to interpret the results. Additionally field data is often very different to lab data, which only replicates a small subset of real user scenarios. This can make it difficult to identify the root causes of poor performance, especially for interactions.

The Long Animation Frames API is a lightweight API that can be used to identify heavy-running JavaScript in the field. A heavy-running script can be either a single long-running script, or a script that runs multiple times during the page lifecycle.

### How to implement

Long animation frames are monitored using the `PerformanceObserver` interface. It emits a `long-animation-frame` entry when an animation frame takes longer than 50ms to render. The entry contains information about the long animation frame, including the duration of the frame and the scripts that were executed during the frame.

The `long-animation-frame` entry contains a `scripts` property which is an array of `PerformanceScript` objects. Each `PerformanceScript` object contains information about the script that was executed during the long animation frame, including the `sourceURL` and `duration` of the script.

#### Example of identifying the longest running scripts that contribute to long animation frames

```javascript
// Accumulate all script entries across the page lifecycle so no
// data is lost between observer callbacks.
const allScripts = [];

const observer = new PerformanceObserver(list => {
  // Collect all script entries across frames to find the biggest offenders.
  allScripts.push(...list.getEntries().flatMap(entry => entry.scripts));

  // Group by sourceURL so you can identify which scripts contribute
  // the most total time, even if each individual invocation is short.
  const scriptSource = [...new Set(allScripts.map(script => script.sourceURL))];
  const scriptsBySource = scriptSource.map(sourceURL => ([sourceURL,
      allScripts.filter(script => script.sourceURL === sourceURL)
  ]));
  const processedScripts = scriptsBySource.map(([sourceURL, scripts]) => ({
    sourceURL,
    count: scripts.length,
    totalDuration: scripts.reduce((subtotal, script) => subtotal + script.duration, 0)
  }));

  // Only include scripts above a certain threshold to reduce noise.
  const heavyScripts = processedScripts.filter(script => {
    return script.totalDuration > 100;
  });

  // Sort by total duration so the worst offenders appear first,
  // making it easier to prioritize optimization efforts.
  heavyScripts.sort((a, b) => b.totalDuration - a.totalDuration);

  // Log to the console for local debugging. In production, replace
  // this with a call to send the data to your analytics service.
  console.table(heavyScripts);
});

// Use buffered: true to capture any long frames that occurred before
// this observer was registered.
observer.observe({type: 'long-animation-frame', buffered: true});
```

### Best Practices

- **DO** prefer the Long Animation Frames API over alternatives like the JS Self-Profiling API, which carries higher runtime overhead.
- **DO** summarize the key information as the Long Animation Frames API contains a lot of detail.
- **DO** send the required information to an analytics service in production.

### Browser support and fallback strategies

Browser support for Long animation frames performance entries: Limited availability.
Supported by: Chrome 123 (Mar 2024) and Edge 123 (Mar 2024).
Unsupported in: Firefox and Safari..

The Long Animation Frames API is ignored by browsers that do not support it, so it can be safely used without fallbacks. In most cases the performance opportunities it identifies will apply to other browsers as well.

---


<a id="identify-inp-causes"></a>

## Identify causes of poor INP

Poor responsiveness to interactions leads to a poor impression of a page being slow or even completely broken. Interaction to Next Paint (INP) is a metric based on the Event Timing API. It measures the worst interaction (minus some outliers) as a measure of the page's responsiveness.

Identifying root causes of an unresponsive web page can be tricky especially as it depends on user interactions and environmental conditions such as device capabilities and network conditions. This makes it even more difficult to diagnose compared to a more repeatable and predictable scenario like page load. Lab data only replicates a small subset of real user scenarios so measuring the causes of slow INP in the field is essential.

The Event Timing API allows for splitting the INP duration into three subparts: Input Delay (processing that is already happening when the interaction happens), Processing Duration (delays due as a direct result of the interaction), and Presentation Delay (delays that are due to rendering the next frame after the interaction). This helps identify if the issue is in other code, the interaction JavaScript code, or browser processing rendering updates respectively rather than jumping straight to the interaction code.

It is possible to gather further insights into JavaScript, style recalculation, and layout work delaying an interaction. A full performance trace using the JS Self-Profiling API is a heavyweight solution that is liable to cause performance problems. The Long Animation Frames API is a lightweight API that can be used in the field to identify slow-running JavaScript and distinguish between style recalculation and layout costs during INP interactions:

- **Script-level forced style and layout (`forcedStyleDuration` and `forcedLayoutDuration`):** Reports synchronous style recalculations (such as calling `getComputedStyle()` after DOM mutations) and forced layouts/reflows (such as reading `getBoundingClientRect()` or `offsetWidth` after mutations) inside a running script during **Input Delay** or **Processing Duration**.
- **Frame-level rendering style and layout (`styleDuration` and `layoutDuration`):** Reports time spent recalculating styles versus updating layout during the frame's rendering update, helping explain high **Presentation Delay**.

Distinguishing style recalculation from layout is critical because they have different root causes and fixes: high style duration points to expensive CSS selector matching or broad style invalidation (remediated by simplifying selectors or reducing rule scope), whereas high layout duration points to expensive geometry calculations or synchronous layout thrashing (remediated by batching DOM reads before writes, simplifying DOM structure, or using CSS containment).

### How to implement

Calculating INP from the raw Event Timing API is complicated and has several nuances. You are advised to use a RUM tool or library to gather this data.

`web-vitals` is an open-source library from Google that calculates the Core Web Vitals including INP, and also includes subparts and long animation frame data for the INP interaction.

### Get attributions for INP interactions using web-vitals library

The `web-vitals` library is a tiny library used to measure Core Web Vitals and other performance metrics. The `onINP()` function can be used to identify the slowest interaction and includes information about the INP subparts, scripts that were executed during the interaction, and style and layout durations using the Long Animation Frames API.

```javascript
// Use the attribution build to get Long Animation Frame data
// alongside the INP metric value.
import { onINP } from 'web-vitals/attribution';

onINP((metric) => {
  const { attribution } = metric;
  const longestScript = attribution.longestScript;

  // Sum rendering-phase style and layout durations across all LoAF entries
  // intersecting the INP interaction (primarily explains presentationDelay).
  let renderStyleDuration = 0;
  let renderLayoutDuration = 0;
  for (const entry of attribution.longAnimationFrameEntries) {
    renderStyleDuration += entry.styleDuration ?? 0;
    renderLayoutDuration += entry.layoutDuration ?? 0;
  }

  // Beacon script, style, and layout attribution for the INP interaction,
  // so you can identify the root cause in production.
  navigator.sendBeacon(
    '/analytics',
    JSON.stringify({
      name: 'INP',
      value: metric.value,
      // These fields give the INP subparts:
      inputDelay: attribution.inputDelay,
      presentationDelay: attribution.presentationDelay,
      processingDuration: attribution.processingDuration,
      interactionTarget: attribution.interactionTarget,
      // These fields identify which script function was responsible
      // for the longest processing during the INP interaction.
      invokerType: longestScript?.entry?.invokerType,
      sourceURL: longestScript?.entry?.sourceURL,
      sourceFunctionName: longestScript?.entry?.sourceFunctionName,
      sourceCharPosition: longestScript?.entry?.sourceCharPosition,
      // subpart indicates which phase (input delay, processing, or
      // presentation delay) the longest script overlapped with most.
      subpart: longestScript?.subpart,
      intersectingDuration: longestScript?.intersectingDuration,
      // Synchronous style and layout work forced inside the longest script
      // (with forcedStyleAndLayoutDuration as a combined fallback):
      forcedStyleDuration: longestScript?.entry?.forcedStyleDuration,
      forcedLayoutDuration: longestScript?.entry?.forcedLayoutDuration,
      forcedStyleAndLayoutDuration: longestScript?.entry?.forcedStyleAndLayoutDuration,
      // Rendering-phase style and layout work across the interaction's frames
      // (with totalStyleAndLayoutDuration as a combined fallback):
      renderStyleDuration,
      renderLayoutDuration,
      totalStyleAndLayoutDuration: attribution.totalStyleAndLayoutDuration
    })
  );
});
```

### Best Practices

- **DO** use INP subparts initially to identify whether the delay is already running JavaScript (input delay), the event handlers JavaScript for the interaction (processing duration), or the subsequent rendering (presentation delay).
- **DO** attempt to identify the biggest blocking JavaScript as additional detail, particularly for input delay, and processing duration.
- **DO** distinguish between style recalculation (`styleDuration`, `forcedStyleDuration`) and layout (`layoutDuration`, `forcedLayoutDuration`) when diagnosing high processing duration or presentation delay: high style times indicate expensive CSS selectors or broad invalidations, while high layout times indicate DOM geometry bottlenecks or synchronous layout thrashing.
- **DO** prefer the Long Animation Frames API for providing this further detail over alternatives like the JS Self-Profiling API, which carries higher runtime overhead.
- **DO** use the `web-vitals` library if no other RUM solution is in place. It can identify the INP interaction and includes information about the subparts and the scripts that were executed during the interaction (using the Long Animation Frames API).
- **DO** beacon back the required information to an analytics service rather than just log it locally.

### Browser support and fallback strategies

Baseline status for Event timing performance entries: Newly available. It's been Baseline since 2025-12-12.
Supported by: Chrome 76 (Jul 2019), Edge 79 (Jan 2020), Firefox 89 (Jun 2021), and Safari 26.2 (Dec 2025).

The Event Timing API is available in most modern browsers and is necessary to calculate INP and the INP subparts. For browsers that do not support this API INP cannot be measured.

Browser support for Long animation frames performance entries: Limited availability.
Supported by: Chrome 123 (Mar 2024) and Edge 123 (Mar 2024).
Unsupported in: Firefox and Safari.

The Long Animation Frames API provides optional, additional details. It can be safely used without fallbacks. In most cases the performance opportunities it identifies will apply to other browsers as well.

If your Baseline target supports the Long Animation Frames API (`long-animation-frames`) but does not support separate style and layout duration properties (`styleDuration` and `layoutDuration` on `PerformanceLongAnimationFrameTiming`, or `forcedStyleDuration` and `forcedLayoutDuration` on `PerformanceScriptTiming`), fall back to the combined style-and-layout timings:
- Use `script.forcedStyleAndLayoutDuration` on `PerformanceScriptTiming` for synchronous forced style and layout work inside scripts.
- Use `metric.attribution.totalStyleAndLayoutDuration` in `web-vitals/attribution` (or compute `(entry.paintTime || entry.startTime + entry.duration) - entry.styleAndLayoutStart` on each `PerformanceLongAnimationFrameTiming` entry) for combined style and layout work.

---


<a id="improve-next-page-load-performance"></a>

## Improve next page load performance

One of the most effective ways to improve page load performance for users navigating a site is to initiate loading the next page they're about to visit *before* they visit it. This can be done through a technique called speculative loading using the Speculation Rules API.

### How it works

Speculative loading works by using JSON-based speculation rules to tell the browser about links that can be prefetched or prerendered improving page load performance when user clicks on them.

The rules can either be a hardcoded list of URLs a `urls` key (known as a list rule), or with a `where` key containing a set of href and CSS selectors used to find links on the page (known as a `document` rule).

Rules can also include an optional `eagerness` property that specifies when the page should be prefetched or prerendered. The `eagerness` property can be set to `immediate`, `eager`, `moderate`, or `conservative`. `immediate` speculates as soon as possible, while the others wait for user signals such as hovering for a short period, for a longer period, or starting to click on the page respectively.

Rules can be combined with different eagerness settings to prefetch eagerly and then prerender when the user interacts more.

### When to use it

Speculative loading is especially useful for static pages, where the content is not likely to change often, and where pages are cheaper to produce—especially if cached at the edge. It can also be used for dynamic pages, but it is important to be careful about the potential for stale content.

Speculative loading is typically used for same-origin links, though more advanced options allow for some cross-origin speculation. This guide concentrates on the more-common same-origin use case.

More eager speculative loading is a good choice for pages that are likely to be visited next, such as a headline article or the next page in a stepped process like a learning a course.

Less eager speculative loading is a good choice when it is less obvious what the user will do next, when there are many links on the page, each equally likely to be visited. By waiting for more signals, such as hovering, or starting to click on the page, you can get a head-start on the next page and improve the user experience, even if it is not fully prefetched or prerendered.

Similarly, prefetch is a more conservative choice than prerender, using less resources (on both the client and the server side) but providing less benefit to the user. It is a good choice for initial implementation, expanding to prerender later when the developer explicitly requests it.

### How to use it

Speculation rules have a JSON-based format and can be included in a `<script type="speculationrules">` tag. The rules can be included in the `<head>` or `<body>` of the document, or can be dynamically added using JavaScript.

A `tag` can also be used, either at a global level or on a per-rule basis. When set, this tag will be included in the `Sec-Speculation-Tags` header, and allows you to identify server-side which speculations were made.

#### Example of a simple URL list rule for prefetching predefined URLs

```html
<script type="speculationrules">
  {
    "tag": "product-page-speculations",
    "prefetch": [
      {
        "urls": ["/product/1", "/product/2", "/product/3"]
      }
    ]
  }
</script>
```

#### Example of a simple document rule for prerendering all same-origin links on a page

```html
<script type="speculationrules">
  {
    "tag": "all-links-speculations",
    "prerender": [{
      "where": { "href_matches": "/*" }
    }]
  }
</script>
```

#### Example of a complex document rule for prerendering links with exclusions for interactive sites

```html
<script type="speculationrules">
  {
    "tag": "speculations-with-exclusions",
    "prerender": [{
      "where": {
        "and": [
          { "href_matches": "/*" },
          { "not": {"href_matches": "/logout"}},
          { "not": {"href_matches": "/logout/*"}},
          { "not": {"href_matches": "/wp-admin"}},
          { "not": {"href_matches": "/wp-admin/*"}},
          { "not": {"href_matches": "/*\\?*(^|&)add-to-cart=*"}},
          { "not": {"selector_matches": ".do-not-prerender"}},
          { "not": {"selector_matches": "[rel~=nofollow]"}}
        ]
      }
    }]
  }
</script>
```

#### Example of a mixed rule set

This example shows a rule set that prefetches all links eagerly, and then goes further than this to prerender those same links when it gets more signals with `moderate` eagerness.

```html
<script type="speculationrules">
  {
    "prefetch": [{
      "tag": "prefetch-speculations",
      "where": { "href_matches": "/*" },
      "eagerness": "eager"
    }],
    "prerender": [{
      "tag": "prerender-speculations",
      "where": { "href_matches": "/*" },
      "eagerness": "moderate"
    }]
  }
</script>
```

### Best Practices

- **DO** use speculation rules to prefetch and prerender pages that the user is likely to visit next.
- **DO** use speculation rules for static sites, where the content is not likely to change often, and where pages are cheaper to produce—especially if cached at the edge.
- **DO** take more care when using speculation rules for dynamic pages, where the content is more likely to change often, may become out of date, and where pages are more expensive to produce.
- **DO** prefer document rules over list rules, as they are more flexible, allow the same rule to be shared across multiple pages, and can be used to prefetch and prerender pages that are not known in advance.
- **DO** consider the trade-offs between prefetch and prerender, and choose the appropriate one for your use case. Prerender is more expensive than prefetch and can cause more unintended side effects in complex applications that display dynamic state, but provides a better user experience. Ask the developer for their preference if unsure.
- **DO** consider the trade-offs between the different `eagerness` levels, and choose the appropriate one for your use case. More eager speculation provides a better user experience but uses more resources and can cause more unintended side effects in complex applications that display dynamic state. Ask the developer for their preference if unsure.
- **DO NOT** overuse speculation rules, for example, to speculate every link on the page. Browsers have limits (2 speculations for non-eager speculations). `immediate` should only be used for a very small number of links.
- **DO NOT** speculate URLs that likely trigger state changes, like `/logout` or `/add-to-cart`, and explicitly exclude them from your speculation rules if they are likely to be included in document rules. A trailing wildcard does not match the bare path, so exclude both forms (for example `"/logout"` and `"/logout/*"`, or `"/wp-admin"` and `"/wp-admin/*"`).
- **DO NOT** use speculation rules on Single Page Applications (SPAs). Speculation rules are designed for multi-page applications (MPAs) where the browser navigates to a new document on each navigation. In SPAs, the browser does not navigate to a new document on each navigation, so speculation rules will not work as expected.

### Browser support and fallback strategies

Browser support for Speculation rules: Limited availability.
Supported by: Chrome 109 (Jan 2023) and Edge 109 (Jan 2023).
Unsupported in: Firefox and Safari.

However, speculative loading is a progressive enhancement. It is perfectly safe to use as an enhancement, and is highly recommended given the potential performance benefits. If a browser does not support speculation rules, it will simply ignore them.

---


<a id="interaction-paint-timing"></a>

## Measure interaction and soft-navigation paint timing

Standard paint and responsiveness metrics leave a measurement gap after the initial page load:

- **`LargestContentfulPaint` (`largest-contentful-paint`)** only measures the initial ("hard") document load and stops emitting entries as soon as the user first interacts with the page.
- **`PerformanceEventTiming` and `event` / Interaction to Next Paint (INP)** measures input responsiveness up to the *very next frame* (such as a button active state or loading spinner), but does not track subsequent asynchronous paints—such as new content rendered after a `fetch()` resolves, or a client-side route transition completes.
- Observing route changes in a Single Page App (SPA) can be difficult outside of framework code. Just monitoring URL updates can over report URL changes that are not linked to route changes (for example, anchor link changes, multiple "redirects" for a single route change).

The `InteractionContentfulPaint` (`interaction-contentful-paint`) and `PerformanceSoftNavigation` (`soft-navigation`) performance entry types fill this gap. They propagate interaction causality across asynchronous tasks (`fetch`, `await`, `setTimeout`) to attribute new contentful paints and Single-Page Application (SPA) route transitions directly back to the user interaction that triggered them.

### How to implement

#### 1. Observe contentful paints triggered by interactions

Use a `PerformanceObserver` with `type: 'interaction-contentful-paint'` and `buffered: true` to observe progressively larger contentful paints attributable to any user interaction.

Each `InteractionContentfulPaint` entry provides:
- `interactionId`: The unique identifier of the initiating user interaction (matching `PerformanceEventTiming.interactionId` and `PerformanceSoftNavigation.interactionId`).
- `startTime`: The timestamp when the initiating user interaction started, relative to the initial hard navigation time origin.
- `paintTime` and `presentationTime`: When the rendering phase ended and when the painted pixels were drawn on screen.
- `duration`: The elapsed time from interaction start to paint presentation (`presentationTime - startTime`).
- `largestContentfulPaint`: A snapshot `LargestContentfulPaint` object containing details about the largest painted element for that interaction so far (`element`, `size`, `url`, `id`, `renderTime`, `loadTime`).

```javascript
/**
 * Observes contentful paints caused by user interactions and invokes a callback
 * whenever an interaction produces a larger contentful paint.
 *
 * @param {(entry: PerformanceEntry) => void} onInteractionPaint
 */
export function observeInteractionPaints(onInteractionPaint) {
  // Feature-detect support before calling observe() so unsupported browsers
  // do not throw or log console warnings.
  if (
    typeof PerformanceObserver === 'undefined' ||
    !PerformanceObserver.supportedEntryTypes?.includes('interaction-contentful-paint')
  ) {
    return null;
  }

  const observer = new PerformanceObserver((list) => {
    for (const entry of list.getEntries()) {
      // entry.duration is already calculated as (entry.presentationTime - entry.startTime),
      // giving the total time from the user interaction to this contentful paint.
      onInteractionPaint(entry);
    }
  });

  // MANDATORY: Pass buffered: true to capture interaction paints that occurred
  // before this observer was registered.
  observer.observe({ type: 'interaction-contentful-paint', buffered: true });
  return observer;
}
```

#### 2. Measure Largest Contentful Paint (LCP) for SPA soft navigations

A soft navigation is emitted by the browser when a trusted user interaction causes both a visible URL change and a contentful paint. To calculate LCP for each soft navigation:

1. Observe both `'soft-navigation'` and `'interaction-contentful-paint'` entries with `buffered: true`.
2. **MANDATORY:** When a `'soft-navigation'` entry is received, seed its initial LCP candidate by calling `softNavEntry.getLargestInteractionContentfulPaint()`. If the application painted content *before* updating the URL (for example, rendering a view and then calling `history.pushState()`), those early `interaction-contentful-paint` entries were emitted before the `soft-navigation` entry and still carry the *previous* `navigationId`.
3. **MANDATORY:** Correlate subsequent `'interaction-contentful-paint'` entries to the active soft navigation by matching `entry.interactionId === softNavEntry.interactionId`, **DO NOT** match by `entry.navigationId`. Using `interactionId` ensures you include paints that occurred before the URL update and exclude paints from later, unrelated interactions on the new route.

```javascript
/**
 * Tracks FCP and LCP for each client-side soft navigation and reports finalized
 * route metrics when the user navigates to a new route or hides the page.
 *
 * @param {(report: {
 *   url: string,
 *   navigationId: number,
 *   interactionId: number,
 *   fcpDuration: number,
 *   lcpDuration: number | null,
 *   lcpElement: Element | null,
 *   lcpSize: number | null
 * }) => void} onSoftNavReport
 */
export function trackSoftNavigationLCP(onSoftNavReport) {
  const supported =
    typeof PerformanceObserver !== 'undefined' &&
    PerformanceObserver.supportedEntryTypes?.includes('soft-navigation') &&
    PerformanceObserver.supportedEntryTypes?.includes('interaction-contentful-paint');

  if (!supported) {
    return null;
  }

  let activeSoftNav = null;
  let activeLcpEntry = null;

  function finalizeCurrentSoftNav() {
    if (!activeSoftNav) return;

    onSoftNavReport({
      // activeSoftNav.name holds the destination URL of the soft navigation.
      url: activeSoftNav.name,
      navigationId: activeSoftNav.navigationId,
      interactionId: activeSoftNav.interactionId,
      // activeSoftNav.duration is (activeSoftNav.presentationTime - activeSoftNav.startTime),
      // which represents First Contentful Paint (FCP) relative to interaction start.
      fcpDuration: activeSoftNav.duration,
      // activeLcpEntry.duration is (activeLcpEntry.presentationTime - activeSoftNav.startTime),
      // representing the soft navigation's LCP duration relative to interaction start.
      lcpDuration: activeLcpEntry ? activeLcpEntry.duration : null,
      lcpElement: activeLcpEntry?.largestContentfulPaint?.element ?? null,
      lcpSize: activeLcpEntry?.largestContentfulPaint?.size ?? null,
    });

    activeSoftNav = null;
    activeLcpEntry = null;
  }

  const softNavObserver = new PerformanceObserver((list) => {
    for (const softNavEntry of list.getEntries()) {
      // Finalize the previous route's metrics before resetting state for the new route.
      finalizeCurrentSoftNav();

      activeSoftNav = softNavEntry;
      // MANDATORY: Seed the LCP candidate with getLargestInteractionContentfulPaint()
      // to capture any attributed contentful paints that occurred before the URL updated.
      activeLcpEntry = softNavEntry.getLargestInteractionContentfulPaint();
    }
  });

  const icpObserver = new PerformanceObserver((list) => {
    for (const icpEntry of list.getEntries()) {
      // MANDATORY: Match by interactionId (not navigationId) so only paints caused
      // by the soft navigation's initiating interaction update the route's LCP.
      if (activeSoftNav && icpEntry.interactionId === activeSoftNav.interactionId) {
        activeLcpEntry = icpEntry;
      }
    }
  });

  softNavObserver.observe({ type: 'soft-navigation', buffered: true });
  icpObserver.observe({ type: 'interaction-contentful-paint', buffered: true });

  // Finalize the active route's LCP when the page is backgrounded or unloaded.
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'hidden') {
      finalizeCurrentSoftNav();
    }
  });

  return { softNavObserver, icpObserver, finalizeCurrentSoftNav };
}
```

#### 3. Measure Core Web Vitals across soft navigations with `web-vitals`

If your goal is to report standard Core Web Vitals (LCP, CLS, and INP) across both hard and soft navigations to an analytics endpoint, use the `web-vitals` library (v6.0.0+) with `{ reportSoftNavs: true }` rather than manually slicing every metric timeline.

```javascript
import { onLCP, onFCP, onCLS, onINP } from 'web-vitals';

function sendToAnalytics(metric) {
  // Example-only endpoint; replace with your real telemetry URL.
  navigator.sendBeacon(
    '/analytics',
    JSON.stringify({
      name: metric.name,
      value: metric.value,
      navigationType: metric.navigationType,
      navigationURL: metric.navigationURL,
    }),
  );
}

// Pass { reportSoftNavs: true } to report metrics per soft navigation in addition
// to the initial hard navigation.
onLCP(sendToAnalytics, { reportSoftNavs: true });
onFCP(sendToAnalytics, { reportSoftNavs: true });
onCLS(sendToAnalytics, { reportSoftNavs: true });
onINP(sendToAnalytics, { reportSoftNavs: true });
```

### Best practices

- **DO** feature-detect `'interaction-contentful-paint'` and `'soft-navigation'` using `PerformanceObserver.supportedEntryTypes?.includes(...)` before calling `observer.observe()`.
- **DO** pass `{ buffered: true }` when observing `'interaction-contentful-paint'` and `'soft-navigation'` so early entries are not missed if analytics code initializes asynchronously.
- **DO** call `softNavEntry.getLargestInteractionContentfulPaint()` when handling a new `soft-navigation` entry so paints that occurred prior to the URL update are included in LCP.
- **DO** match `interaction-contentful-paint` entries to a soft navigation using `interactionId`, not `navigationId`.
- **DO** use `entry.duration` (or `entry.presentationTime - entry.startTime`) to measure interaction paint latency, rather than reporting `entry.presentationTime` directly. All `PerformanceEntry` timestamps are measured from the initial hard page load time origin, not from the soft navigation start.
- **DO NOT** rely on `performance.getEntriesByType('soft-navigation')` to monitor long-lived single-page applications, as the browser's buffer is limited to the first 50 soft navigation entries.

### Fallback strategies

Browser support for Interaction contentful paint performance entries: Limited availability.
Supported by: Chrome 151 (Jul 2026) and Edge 151 (Jul 2026).
Unsupported in: Firefox and Safari.

Browser support for Soft navigation performance entries: Limited availability.
Supported by: Chrome 151 (Jul 2026) and Edge 151 (Jul 2026).
Unsupported in: Firefox and Safari.

If your Baseline target includes browsers that do not support `InteractionContentfulPaint` or `PerformanceSoftNavigation`, treat these APIs as a progressive enhancement for Real User Monitoring (RUM):

1. **Feature detection and graceful degradation:** Guard observer registration with `PerformanceObserver.supportedEntryTypes?.includes('interaction-contentful-paint')` and `PerformanceObserver.supportedEntryTypes?.includes('soft-navigation')`. In browsers lacking support, skip registering the observers so your application runs without throwing errors.
2. **Keep standard hard-navigation observers active:** Continue observing standard `'largest-contentful-paint'`, `'event'`, and `'layout-shift'` entries across all browsers. Because `LargestContentfulPaint` is finalized on the first user interaction regardless of soft-navigation support, measuring soft navigations in supporting browsers does not alter or break initial hard-load LCP measurements.

---


<a id="interactions-in-complex-layouts"></a>

## Optimizing Interactions in Complex Layouts

Maintain high frame rates (60FPS) and eliminate interaction latency during drag-and-drop or heavy mutations in complex, multi-column layouts like Kanban boards or massive data grids.

### Overview

In complex layouts, performing a minor change to a single item—such as dragging a card or editing a cell—can trigger a chain reaction of style and layout calculations that forces the browser to reflow the entire page. This results in dropped frames and high Interaction to Next Paint (INP) latency.

By applying `content-visibility: auto` to self-contained layout regions (like columns in a Kanban board), you can isolate rendering work.

#### Mechanism for On-Screen Elements

It is important to understand how `content-visibility: auto` benefits elements that are **already visible on the screen**:

*   For visible elements, the browser **does not** skip rendering.
*   Instead, the performance benefit comes entirely from the **CSS containments** that the property automatically enforces (i.e., layout, style, and paint).
*   This containment acts as a boundary. If a mutation occurs inside a container with containment applied, the browser knows that the changes cannot affect the geometry or styles of elements outside that container. The page reflow is isolated, preventing a global layout recalculation.

### Implementation

#### 1. Identify Containment Regions

Apply `content-visibility: auto` to large, self-contained containers that represent isolated layout units (e.g., grid columns, board lists).

```css
.board-column {
  /* Apply containment boundaries */
  content-visibility: auto;
  
  /* Mandatory: Provide a placeholder size to prevent layouts shifts.
     For a vertical column, define a reasonable width and height. 
     - 'auto' is optional and enables the browser to remember the actual size
       once rendered. It must be paired with a <length> value to be used for
       the first render.
     - '300px' is the estimated width of this element. This can be any valid
      CSS <length> value. Replace it with the expected width of your
      component.
     - '800px' is the estimated height of this element. This can be any valid
      CSS <length> value. Replace it with the expected height of your
      component.
   */
  contain-intrinsic-size: auto 300px auto 800px;
}
```

#### 2. Manage Interactions

Ensure that interactions occurring inside the column benefit from the containment.

```javascript
// Example: Drag and drop item movement
function moveItemToColumn(itemId, columnId) {
  const item = document.getElementById(itemId);
  const column = document.getElementById(columnId);
  
  // The browser will only reflow this specific column, 
  // not the entire board layout!
  column.appendChild(item);
}
```

#### Fallback strategies

Baseline status for content-visibility: Newly available. It's been Baseline since 2025-09-15.
Supported by: Chrome 108 (Nov 2022), Edge 108 (Dec 2022), Firefox 130 (Sep 2024), and Safari 26 (Sep 2025).

The property degrades gracefully. In unsupported browsers:
*   The property is ignored, and mutations will cause the standard global reflow.
*   To achieve a similar isolation effect in older browsers, you can fall back to applying containment manually:

```css
@supports not (content-visibility: auto) {
  .board-column {
    /* Manual fallback for containment */
    contain: layout style paint;
  }
}
```

---


<a id="large-scene-rendering"></a>

## Rendering scenes with thousands of different objects

CAD viewers, design tools, and map renderers often draw thousands of objects that differ in mesh, material, or style. Large 3D worlds, such as cities or terrain, also need to decide on every frame which of their objects the camera can see. When each object is a separate draw call, issuing thousands of `setPipeline()`, `setBindGroup()`, `setVertexBuffer()`, and `draw()` calls from JavaScript on every `requestAnimationFrame` keeps the main thread busy, even when the GPU can easily draw the geometry.

WebGPU reduces this work in two ways that WebGL 2 doesn't support:

- **Render bundles** (`GPURenderBundle`, recorded with a `GPURenderBundleEncoder`) record and validate a sequence of draw commands once. Each frame, `renderPass.executeBundles([bundle])` replays the whole sequence with one call, so the per-frame JavaScript, browser-to-GPU-process communication, and WebGPU validation costs no longer grow with the number of draw calls.
- **Compute shaders and indirect draws** decide on the GPU which objects to draw and how many, so JavaScript doesn't loop over the objects on every frame.

The GPU still executes every draw, and the browser still translates each draw into native GPU API commands. The actual savings depend on the scene, the browser, and the device, so measure frame times before and after.

> [!NOTE]
> For calculations that don't draw to the screen, see `data-parallel-computation` (via `npx -y modern-web-guidance@latest retrieve "data-parallel-computation"`).

### Choose when WebGPU is faster

WebGPU can be faster than WebGL 2 for scenes that need something WebGL 2 can't do. Measure with realistic scenes to confirm:

- **Thousands of different objects that stay the same between frames** (WebGPU render bundles): CAD assemblies with many parts and materials, design tools with many layers, or maps with differently styled tiles. In WebGL 2, every object is a separate draw call that JavaScript issues and the browser validates again on every frame. A WebGPU render bundle records and validates these draws once, and replays them with one call per frame. Transforms, colors, and camera data can still change every frame.
- **Visibility that changes every frame across many objects** (WebGPU compute shaders and indirect draws, see "Cull objects on the GPU"): large cities, terrain, or point clouds where the camera moves. A compute shader tests every object on the GPU and writes the number of visible objects into a buffer, and `drawIndexedIndirect()` reads the count from that buffer, so JavaScript doesn't loop over the objects. Indirect draws can be recorded in a render bundle. WebGL 2 has no compute shaders or indirect draws, so the CPU has to decide what to draw.
- **Instances that change on the GPU every frame** (WebGPU compute shaders): particle simulations or animated crowds. A compute shader updates each instance's data in a storage buffer, and the instanced draw reads it directly. WebGL 2 needs workarounds, such as transform feedback or copying data between textures, or updates the data in JavaScript and uploads it every frame.

For **many copies of the same mesh whose data is static or updated by JavaScript**, such as map markers or grid tiles, WebGPU isn't faster: an instanced draw is one call in both APIs, and the GPU does the same work. In a WebGPU renderer, draw identical meshes with one `draw(vertexCount, instanceCount)` call that reads each instance's data through `@builtin(instance_index)`, and record it inside the bundle.

Draw calls that change every frame, such as a selection highlight, can be recorded as regular draw calls in the same render pass as a bundle.

### Create the GPU device

Request a new adapter each time you create a device, including after device loss: an adapter can create only one device.

- `requestAdapter()` resolves to `null` when no suitable GPU is available. `requestDevice()` can reject, for example when the requested features or limits aren't supported. Treat both cases as "use the fallback".
- Request only the optional features and limits your app uses. A device enforces exactly the limits it was created with, so an app that requests only what it needs gets the same validation errors on every device, instead of depending on the limits of the development machine. Higher limits can also cost performance on some devices.
- Request `shader-f16` only when the app uses `f16` and the adapter supports it. Requesting an unsupported feature makes `requestDevice()` reject.
- The default `maxStorageBufferBindingSize` (128 MiB) and `maxBufferSize` (256 MiB) are enough for most apps. Request larger limits only when your data needs them, and no more than the adapter supports.

```js
const LARGE_BUFFER_BYTES = 1024 * 1024 * 1024; // 1 GiB: set this to the largest buffer your app creates

// Returns null when the GPU path isn't available; use the fallback then.
async function createGpuDevice({ f16 = false, largeBuffers = false } = {}) {
  if (!('gpu' in navigator)) return null;
  try {
    const adapter = await navigator.gpu.requestAdapter(); // New adapter per device
    if (!adapter) return null;
    // Only request what's needed. The device enforces exactly the features and limits it
    // was created with, so exceeding a default limit fails on every device, not only on
    // users' devices with lower limits than the development machine.
    const supportsF16 = f16 && adapter.features.has('shader-f16');
    const requiredLimits = {};
    if (largeBuffers) {
      requiredLimits.maxBufferSize = Math.min(LARGE_BUFFER_BYTES, adapter.limits.maxBufferSize);
      requiredLimits.maxStorageBufferBindingSize =
        Math.min(LARGE_BUFFER_BYTES, adapter.limits.maxStorageBufferBindingSize);
    }
    const device = await adapter.requestDevice({
      requiredFeatures: supportsF16 ? ['shader-f16'] : [],
      requiredLimits,
    });
    return { device, supportsF16 };
  } catch {
    return null;
  }
}
```

If you need more resources, for example to process datasets as large as the GPU allows, request the adapter's maximums instead. Check the resulting `device.limits` before allocating, because the maximums differ between devices:

```js
const device = await adapter.requestDevice({
  requiredLimits: {
    maxBufferSize: adapter.limits.maxBufferSize,
    maxStorageBufferBindingSize: adapter.limits.maxStorageBufferBindingSize,
  },
});
```

The default limits are enough for this guide, and it doesn't use `f16`, so don't request either:

```js
const gpu = await createGpuDevice({ f16: false, largeBuffers: false });
if (!gpu) return useFallbackRenderer();
const { device } = gpu;
const presentationFormat = navigator.gpu.getPreferredCanvasFormat();
```

Create the pipelines, buffers, and bind groups first, and get the WebGPU canvas context only after they succeed. A canvas that already has a WebGPU context returns `null` from `getContext('webgl2')` and `getContext('2d')`, so the fallback renderer can't use it:

```js
const context = canvas.getContext('webgpu');
context.configure({ device, format: presentationFormat });
```

### Record the render bundle

Record the bundle once, outside the animation loop:

- **Match the render pass:** the encoder's `colorFormats`, `depthStencilFormat`, and `sampleCount` must match the render pass that executes the bundle. If the pass makes its depth or stencil attachment read-only, record the bundle with `depthReadOnly` or `stencilReadOnly` set to `true` as well. Otherwise `executeBundles()` produces a validation error.
- **Set all state inside the bundle:** a bundle doesn't inherit the pipeline, bind groups, or vertex and index buffers set on the render pass, so set them inside the bundle. Viewport, scissor rectangle, blend constant, and stencil reference can't be recorded in a bundle; the bundle uses the values set on the render pass.
- **Share bind groups across pipelines:** with `layout: 'auto'`, each pipeline gets its own bind group layouts, and a bind group created for one pipeline can't be used with another. To bind shared camera data once for every pipeline in the bundle, create the pipelines with one explicit `GPUPipelineLayout`.
- **Check for errors:** `finish()` doesn't throw. An invalid bundle reports a validation error, so record it inside an error scope.

This example binds the shared camera uniforms once at `@group(0)` and each object's uniforms at `@group(1)`. Sort the objects by pipeline and mesh, so that the bundle changes state only when it needs to:

```js
async function recordSceneBundle(device, format, cameraBindGroup, objects) {
  device.pushErrorScope('validation');
  const encoder = device.createRenderBundleEncoder({
    colorFormats: [format],
    // Add depthStencilFormat and sampleCount if the render pass uses them.
  });
  encoder.setBindGroup(0, cameraBindGroup); // Shared camera uniforms

  let pipeline = null;
  let mesh = null;
  for (const object of objects) { // Sorted by pipeline, then mesh
    if (object.pipeline !== pipeline) {
      pipeline = object.pipeline;
      encoder.setPipeline(pipeline);
    }
    if (object.mesh !== mesh) {
      mesh = object.mesh;
      encoder.setVertexBuffer(0, mesh.vertexBuffer);
    }
    encoder.setBindGroup(1, object.bindGroup); // Per-object uniforms
    encoder.draw(mesh.vertexCount);
  }

  const bundle = encoder.finish();
  if (await device.popErrorScope()) return null; // Use the fallback renderer
  return bundle;
}
```

### Draw the bundle every frame

Each frame, write the data that changed into the buffers the bundle already uses, then replay the bundle. `executeBundles()` clears the render pass's pipeline, bind groups, and vertex and index buffers, so set them again before any regular draw call that follows it in the same pass:

```js
function renderFrame() {
  // Changing buffer contents doesn't require re-recording the bundle.
  device.queue.writeBuffer(cameraUniformBuffer, 0, cameraMatrixData);

  const commandEncoder = device.createCommandEncoder();
  const renderPass = commandEncoder.beginRenderPass({
    colorAttachments: [{
      view: context.getCurrentTexture().createView(),
      clearValue: { r: 0.05, g: 0.08, b: 0.14, a: 1 },
      loadOp: 'clear',
      storeOp: 'store',
    }],
  });

  renderPass.executeBundles([sceneBundle]); // Replays every recorded draw call

  // A regular draw call after the bundle must set its state again.
  renderPass.setPipeline(highlightPipeline);
  renderPass.setBindGroup(0, cameraBindGroup);
  renderPass.setBindGroup(1, selectionBindGroup);
  renderPass.setVertexBuffer(0, selectionMesh.vertexBuffer);
  renderPass.draw(selectionMesh.vertexCount);

  renderPass.end();
  device.queue.submit([commandEncoder.finish()]);
}
```

### Update the scene without re-recording every frame

Creating a bundle encoder on every frame removes the benefit of bundles. Re-record a bundle only when the recorded commands or the resources they reference change:

- Objects are added, removed, or reordered, or an object switches to another mesh, pipeline, or bind group.
- A buffer, texture, or bind group used by the bundle is replaced or destroyed.
- The color format, depth-stencil format, or sample count of the render pass changes.
- The device is lost, and you create a new one.

These changes don't need a new bundle:

- New transforms, colors, or camera matrices written with `device.queue.writeBuffer()` into buffers the bundle already uses.
- A canvas resize, because the viewport and scissor rectangle come from the render pass. Recreate depth or multisampled textures at the new size, keeping the same format and sample count.

### Cull objects on the GPU

When the camera moves through a large scene, a compute shader can test every object against the camera's view frustum and build the list of visible objects on the GPU. An indirect draw then reads its instance count from a GPU buffer, so the draw commands stay the same on every frame and can be recorded in a render bundle:

- Create the draw arguments buffer with `GPUBufferUsage.INDIRECT | GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST`, and fill in the mesh's index count once.
- Reset the instance count to 0 before the compute pass on every frame.
- Use one indirect draw, with its own arguments, for each mesh. Core WebGPU has no multi-draw-indirect call.
- Keep `firstInstance` at 0, because a non-zero value requires the optional `indirect-first-instance` feature. Look up each object through the visible list instead.

```wgsl
struct Bounds { center: vec3f, radius: f32 };
struct DrawArgs { // Layout read by drawIndexedIndirect()
  indexCount: u32,
  instanceCount: atomic<u32>,
  firstIndex: u32,
  baseVertex: i32,
  firstInstance: u32,
};

@group(0) @binding(0) var<storage, read> bounds: array<Bounds>;
@group(0) @binding(1) var<uniform> planes: array<vec4f, 6>; // Camera frustum planes
@group(0) @binding(2) var<storage, read_write> visible: array<u32>;
@group(0) @binding(3) var<storage, read_write> args: DrawArgs;

@compute @workgroup_size(64)
fn cull(@builtin(global_invocation_id) id: vec3u) {
  let i = id.x;
  if (i >= arrayLength(&bounds)) { return; }
  for (var p = 0u; p < 6u; p++) {
    if (dot(planes[p].xyz, bounds[i].center) + planes[p].w < -bounds[i].radius) { return; }
  }
  visible[atomicAdd(&args.instanceCount, 1u)] = i;
}
```

The vertex shader reads the object's index from the visible list with `visible[instanceIndex]`, where `instanceIndex` is `@builtin(instance_index)`. Declare the list there as read-only, because vertex shaders can't use writable storage buffers. Don't copy the compute shader's `read_write` declaration:

```wgsl
@group(0) @binding(0) var<storage, read> visible: array<u32>; // In the vertex shader
```

The bundle records `setIndexBuffer()` for the mesh before `drawIndexedIndirect()`. Each frame, JavaScript writes the new frustum planes, runs the compute pass, and replays the bundle that contains `drawIndexedIndirect(argsBuffer, 0)`:

```js
device.queue.writeBuffer(planesBuffer, 0, frustumPlanes);
device.queue.writeBuffer(argsBuffer, 4, new Uint32Array([0])); // Reset instanceCount

const commandEncoder = device.createCommandEncoder();
const cullPass = commandEncoder.beginComputePass();
cullPass.setPipeline(cullPipeline);
cullPass.setBindGroup(0, cullBindGroup);
cullPass.dispatchWorkgroups(Math.ceil(objectCount / 64));
cullPass.end();

const renderPass = commandEncoder.beginRenderPass(renderPassDescriptor);
renderPass.executeBundles([sceneBundle]); // Draws only the visible objects
renderPass.end();
device.queue.submit([commandEncoder.finish()]);
```

### Handle GPU errors and device loss

GPU setup and execution can fail after detection succeeds. Most WebGPU calls don't throw: `createBuffer()`, `createBindGroup()`, encoder commands such as `dispatchWorkgroups()` or `draw()`, and `submit()` report validation and out-of-memory errors to error scopes, or to the device's `uncapturederror` event, and return objects that are silently invalid. An invalid submit is dropped, and `mapAsync()` can still resolve with stale or zeroed data. One exception: `device.queue.writeBuffer()` throws an `OperationError` when the number of bytes to write isn't a multiple of 4, which is why `f16` data needs padding. In each case, switch to the fallback (a CPU implementation for computations, or another renderer for graphics) instead of using the result:

- **Setup fails:** `createGpuDevice()` returns `null`, `createComputePipelineAsync()` or `createRenderPipelineAsync()` rejects, or an error scope around buffer and bind group creation reports an error.
- **Data exceeds the device limits:** buffers larger than `maxBufferSize`, or bindings larger than `maxStorageBufferBindingSize`, produce a validation error. Check sizes before allocating.
- **The GPU runs out of memory:** allocation failures are reported as a `GPUOutOfMemoryError` through an `'out-of-memory'` error scope.
- **A run fails:** wrap each run's `encoder.finish()` and `submit()` in a `'validation'` error scope, because invalid encoder commands are reported when the encoder finishes. Discard the result if the scope reports an error. `mapAsync()` rejects if the device is lost, and `popErrorScope()` then resolves to `null`.
- **An error escapes every scope:** it's reported to the `uncapturederror` event.
- **The device is lost** (driver reset or GPU process crash): `device.lost` resolves. Switch to the fallback, or create a new device with a new adapter.

```js
// Setup: check limits, then capture allocation and validation errors.
const maxBytes = Math.min(device.limits.maxBufferSize, device.limits.maxStorageBufferBindingSize);
if (data.byteLength > maxBytes) return useFallback();

device.pushErrorScope('out-of-memory');
device.pushErrorScope('validation');
const dataBuffer = device.createBuffer({
  size: data.byteLength,
  usage: GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST,
});
const validationError = await device.popErrorScope(); // Scopes pop in reverse order
const oomError = await device.popErrorScope();
if (validationError || oomError) return useFallback();
device.queue.writeBuffer(dataBuffer, 0, data); // Write only to a buffer known to be valid

// Each run: an invalid command buffer is dropped without an exception.
device.pushErrorScope('validation');
device.queue.submit([encoder.finish()]);
if (await device.popErrorScope()) return useFallback();

// Errors outside any error scope, and device loss. One failure can trigger several of
// these (a single invalid pass reports errors from both finish() and submit()), so react
// only while this device is still the active one.
device.addEventListener('uncapturederror', () => {
  if (gpu?.device === device) useFallback();
});
device.lost.then((info) => {
  if (info.reason !== 'destroyed' && gpu?.device === device) useFallback();
});
```

In this snippet, `gpu` holds the active GPU resources after setup succeeds. `useFallback()` switches to the fallback, destroys the device, and sets `gpu` to `null`. Make it safe to call more than once, for example with a flag that records that the fallback is already active.

A render bundle can only be used with the device that recorded it. When you create a new device after device loss, recreate the pipelines, buffers, and bind groups, and record the bundles again. To switch a canvas that already has a WebGPU context to the fallback renderer, replace it with a new `<canvas>` element.

### Verify before finishing

Test the result. Check each of these, and fix and re-test any that fail:

- **No WebGPU:** with WebGPU unavailable, or with `requestAdapter()` resolving to `null`, the scene renders with the fallback renderer.
- **Setup failure:** when `requestDevice()` or pipeline creation fails, the page shows the fallback renderer instead of staying in a loading state.
- **Data updates:** changing object positions or colors with `writeBuffer()` shows up on screen without re-recording the bundle.
- **Scene changes:** adding or removing objects re-records the bundle once, not on every frame.
- **GPU culling:** if the scene culls on the GPU, objects outside the view aren't drawn, objects inside it are, and the result follows the camera without any JavaScript loop over the objects.
- **Frame time:** the JavaScript time per frame, measured with realistic object counts, is lower than with regular draw calls.
- **Accessibility:** the canvas has a text alternative, such as `role="img"` with an `aria-label`, and continuous animation stops when `prefers-reduced-motion: reduce` matches.

### Alternative solutions

Some open-source rendering engines use these WebGPU features for you, and render with WebGL 2 when WebGPU isn't available:

- **Babylon.js** (3D): snapshot rendering records the scene into render bundles, and compute shaders can update or cull instances.
- **PixiJS** (2D): its WebGPU renderer can record static parts of the scene into render bundles.
- **PlayCanvas** (3D): indirect draws whose arguments a compute shader writes, for GPU culling and GPU-updated instances.
- **Three.js** (3D): `BundleGroup` in its WebGPU renderer records the objects it contains into a render bundle, and compute shaders can write the arguments of indirect draws.

If the app already uses one of these engines, use its support for these features instead of recording bundles or writing culling shaders yourself. Apply the same practices as the native path: keep the recorded objects stable between frames, update their data instead of re-recording, and keep a fallback.

### Fallback strategies

#### WebGPU fallback

Browser support for WebGPU: Limited availability.
Supported by: Chrome 144 (Jan 2026), Edge 144 (Jan 2026), and Safari 26 (Sep 2025).
Unsupported in: Firefox.

When `'gpu' in navigator` is false, `requestAdapter()` resolves to `null`, or GPU setup or rendering fails, draw the scene with WebGL 2. What the fallback loses depends on the scene:

- **Many copies of the same mesh:** nothing. Draw them with `gl.drawArraysInstanced()` or `gl.drawElementsInstanced()`.
- **Thousands of different objects:** WebGL 2 has no render bundles, so JavaScript issues every draw call on every frame. Reduce the number of calls: sort objects by material, merge static meshes that share a material into one buffer, and use instancing where meshes repeat. The `WEBGL_multi_draw` extension, where available, draws several ranges with one call.
- **Instances updated on the GPU:** update the instance data in JavaScript and upload it with `gl.bufferSubData()` every frame, or compute it on the GPU with transform feedback.
- **GPU culling:** WebGL 2 has no compute shaders or indirect draws, so cull on the CPU, for example against a bounding-volume hierarchy, and draw only the visible objects. To keep the main thread free, render from a worker with `OffscreenCanvas`.

For static 2D layers, and as a last resort when WebGL 2 isn't available either, use the 2D canvas with a cached layer: draw the layer once to an offscreen canvas (`OffscreenCanvas` or a `<canvas>` that isn't in the page), and copy it to the visible canvas with one `drawImage()` call. Redraw the cache only when the layer changes. This doesn't work for layers that change every frame.

The scene stays visible in the fallback, with a lower frame rate for large scenes.

```js
function createLayerCache(width, height, drawLayer) {
  const cache = new OffscreenCanvas(width, height);
  drawLayer(cache.getContext('2d')); // Draw thousands of shapes once
  return cache;
}

// Redraw the visible canvas only when the scene or the layer changes.
function drawFromCache(ctx, cache) {
  ctx.clearRect(0, 0, ctx.canvas.width, ctx.canvas.height);
  ctx.drawImage(cache, 0, 0);
}
```

#### `WEBGL_multi_draw` fallback

Browser support for WEBGL_multi_draw WebGL extension: Limited availability.
Supported by: Chrome 86 (Oct 2020), Edge 86 (Oct 2020), and Safari 15 (Sep 2021).
Unsupported in: Firefox.

When `gl.getExtension('WEBGL_multi_draw')` returns `null`, issue the draws one by one with `gl.drawElements()`, or `gl.drawElementsInstanced()` for repeated meshes.

---


<a id="lazy-load-video-and-audio"></a>

## Lazy load video and audio

Media elements (`<video>` and `<audio>`) and their associated resources (such as `<video poster>` images and preloaded metadata) consume significant network and storage bandwidth during initial page load. Even when `preload="metadata"` or `preload="none"` is set on a `<video>`, the browser eagerly fetches its `poster` image immediately, and `preload="metadata"` still initiates range requests for media headers across every player on the page.

Adding `loading="lazy"` to offscreen `<video>` and `<audio>` elements instructs the browser to defer all media network requests—including `poster` image downloads, `preload` hints, and `autoplay` execution—until the element reaches a browser-calculated distance from the visual viewport.

### How to implement

1. **Add `loading="lazy"` to offscreen media**: Apply `loading="lazy"` to `<video>` and `<audio>` elements positioned below the fold. Omit the `loading` attribute on above-the-fold media so it defaults to `eager`.
2. **Set explicit `width` and `height` on `<video>` elements**: Always specify integer `width` and `height` attributes (in CSS pixels) on `<video>`. Unloaded videos default to `300`×`150` dimensions; without explicit sizing, a lazy-loaded video may fail to intersect the visible viewport and never load, or cause disruptive layout shifts (CLS) when it loads.
3. **Include the `controls` attribute on `<audio>` elements**: Always include `controls` on `<audio loading="lazy">`. Because `<audio>` elements have no intrinsic visual box without browser controls, an `<audio loading="lazy">` element without `controls` cannot visibly intersect the viewport and will never load or autoplay.
4. **Coordinate `preload` and `poster` attributes**:
   - On `<video loading="lazy">`, both the `poster` image fetch and the `preload` behavior (`none`, `metadata`, or `auto`) are deferred until the video approaches the viewport.
   - Pair `loading="lazy"` with `preload="none"` when the user must explicitly press play after scrolling to the media, or `preload="metadata"` when duration and initial frame data should populate automatically once the player enters the viewport.
5. **Handle lazy `autoplay` safely**: When `loading="lazy"` is combined with `autoplay` on a muted `<video>` (or an opt-in `<audio controls>`), playback and downloading wait until the element approaches the viewport. Always respect `@media (prefers-reduced-motion: reduce)` before autoplaying motion media.

If the media is intended to autoplay, with audio playing for longer than 3 seconds then there must be a way to either pause, stop, or independently alter the volume of the audio, in order to adhere to WCAG 1.4.2 Audio Control.

### Example code

```html
<!-- Above-the-fold hero video: DO NOT use loading="lazy".
     Omit loading (defaults to "eager") so the poster and initial media load immediately. -->
<video
  controls
  width="1280"
  height="720"
  poster="/images/hero-poster.jpg"
  preload="metadata"
>
  <source src="/media/keynote.webm" type="video/webm">
  <source src="/media/keynote.mp4" type="video/mp4">
  <track src="/media/keynote-en.vtt" kind="captions" srclang="en" label="English">
</video>

<!-- Below-the-fold video player:
     MANDATORY: Specify integer width and height attributes so the unloaded video
     has a non-zero layout box to intersect the viewport and avoids layout shift.
     Both the poster image and preload="metadata" are deferred until near the viewport. -->
<video
  controls
  loading="lazy"
  width="800"
  height="450"
  poster="/images/tutorial-poster.jpg"
  preload="metadata"
>
  <source src="/media/tutorial.webm" type="video/webm">
  <source src="/media/tutorial.mp4" type="video/mp4">
  <track src="/media/tutorial-en.vtt" kind="captions" srclang="en" label="English">
</video>

<!-- Below-the-fold inline product loop:
     With loading="lazy" and autoplay, downloading and playback wait until the
     video approaches the viewport. Include muted and playsinline for autoplay. -->
<video
  controls
  loading="lazy"
  autoplay
  loop
  muted
  playsinline
  width="640"
  height="360"
  poster="/images/feature-loop-poster.jpg"
>
  <source src="/media/feature-loop.webm" type="video/webm">
  <source src="/media/feature-loop.mp4" type="video/mp4">
  <track src="/media/feature-loop-en.vtt" kind="captions" srclang="en" label="English">
</video>

<!-- Below-the-fold audio player:
     MANDATORY: Include the controls attribute. Lazy-loaded <audio> without
     controls is invisible, cannot intersect the viewport, and will never load. -->
<figure>
  <figcaption id="episode-title">Episode 42: Browser Architecture Deep Dive</figcaption>
  <audio
    controls
    loading="lazy"
    preload="metadata"
    src="/media/episode-42.mp3"
    aria-labelledby="episode-title"
    aria-details="episode-transcript"
  ></audio>
  <details id="episode-transcript">
    <summary>View transcript</summary>
    <p>Transcript content for Episode 42...</p>
  </details>
</figure>
```

```javascript
// Pause autoplaying videos when the user prefers reduced motion
const reducedMotionQuery = window.matchMedia('(prefers-reduced-motion: reduce)');

function syncReducedMotion(prefersReducedMotion) {
  for (const video of document.querySelectorAll('video[autoplay]')) {
    if (prefersReducedMotion) {
      video.removeAttribute('autoplay');
      video.pause();
    }
  }
}

syncReducedMotion(reducedMotionQuery.matches);
reducedMotionQuery.addEventListener('change', (event) => {
  syncReducedMotion(event.matches);
});
```

### Best practices

- **MANDATORY**: Always set explicit `width` and `height` attributes on `<video>` elements. Unloaded videos have a `300`×`150` intrinsic size and will never load if they do not intersect a visible part of the page.
- **MANDATORY**: Always include the `controls` attribute on `<audio loading="lazy">` elements. Lazy-loaded `<audio>` elements without `controls` are not rendered visibly and will never load or autoplay.
- **DO NOT** apply `loading="lazy"` to above-the-fold or Largest Contentful Paint (LCP) `<video>` elements, as it delays fetching both the `poster` image and video data.
- **DO** omit the `loading` attribute when default eager loading is desired rather than explicitly writing `loading="eager"`.
- **DO NOT** rely on the `window` `load` event to detect when lazy-loaded `<video>` or `<audio>` elements have loaded. The `load` event fires based only on eager-loaded media, even if a `loading="lazy"` media element is initially inside the visual viewport.
- **DO** note that browsers only defer `loading="lazy"` media when JavaScript is enabled (an anti-tracking measure to prevent servers from inferring scroll position via media requests when scripting is disabled).

### Fallback strategy

Browser support for Lazy-loading media: Limited availability.
Supported by: Chrome 150 (Jun 2026) and Edge 150 (Jul 2026).
Unsupported in: Firefox and Safari.

If your Baseline target does not support `loading="lazy"` on `<video>` and `<audio>`, choose between progressive enhancement and an `IntersectionObserver` fallback based on how strictly bandwidth must be conserved:

#### Progressive enhancement (recommended default)

Browsers that do not recognize `loading="lazy"` on `<video>` and `<audio>` ignore the attribute and fall back to standard loading governed by the `preload` attribute. Pairing `loading="lazy"` with `preload="none"` or `preload="metadata"` ensures unsupported browsers still avoid downloading the full media file upfront, though `<video poster>` images and `preload="metadata"` headers will be fetched eagerly.

#### Custom code fallback (`IntersectionObserver`)

When your Baseline target requires strictly deferring `<video poster>` downloads, `preload="metadata"` requests, or viewport-triggered playback in browsers without native support, feature-detect `Object.hasOwn(HTMLMediaElement.prototype, 'loading')`, then fall back to `IntersectionObserver`:

```javascript
// Feature-detect native media lazy loading on HTMLMediaElement.prototype
const supportsLazyMedia = Object.hasOwn(HTMLMediaElement.prototype, 'loading');

if (!supportsLazyMedia) {
  const lazyMediaElements = document.querySelectorAll(
    'video[loading="lazy"], audio[loading="lazy"][controls]',
  );

  // Example-only rootMargin value; adjust distance threshold for your layout
  const mediaObserver = new IntersectionObserver(
    (entries, observer) => {
      for (const entry of entries) {
        if (!entry.isIntersecting) continue;

        const media = entry.target;

        // Restore deferred poster and preload attributes when entering the viewport
        if (media.dataset.poster) {
          media.poster = media.dataset.poster;
          delete media.dataset.poster;
        }

        if (media.dataset.preload) {
          media.preload = media.dataset.preload;
          delete media.dataset.preload;
        }

        if (media.dataset.src) {
          media.src = media.dataset.src;
          delete media.dataset.src;
        }

        for (const source of media.querySelectorAll('source[data-src]')) {
          source.src = source.dataset.src;
          delete source.dataset.src;
        }

        media.load();
        observer.unobserve(media);
      }
    },
    { rootMargin: '200px 0px' },
  );

  for (const media of lazyMediaElements) {
    // Hold back network fetches in unsupported browsers until intersection
    if (media.hasAttribute('poster')) {
      media.dataset.poster = media.getAttribute('poster');
      media.removeAttribute('poster');
    }
    if (media.hasAttribute('preload') && media.getAttribute('preload') !== 'none') {
      media.dataset.preload = media.getAttribute('preload');
    }
    media.preload = 'none';
    mediaObserver.observe(media);
  }
}
```

---


<a id="optimize-image-priority"></a>

## Optimize image priority

Browsers use heuristics to assign loading priorities to images, but these defaults may not always align with your page's Largest Contentful Paint (LCP).

Using `fetchpriority` on an `<img>` element allows you to explicitly signal an image's importance to the browser, ensuring critical images load faster while non-essential ones don't compete for bandwidth.

The `loading=lazy` attribute prevents images from being downloaded at all when sufficiently off-screen which can further help prioritize images.

### How to implement

1. **Identify the LCP image**: Determine which image is the most likely candidate for the Largest Contentful Paint (usually the hero image at the top of the page).
2. **Elevate LCP priority**: Add `fetchpriority="high"` to the `<img>` element for the LCP candidate.
3. **Deprioritize non-critical images**: For images that are part of a secondary UI or are only revealed after user interaction (like mega menus, modals, or off-screen carousel slides), add `fetchpriority="low"`.
4. **Optimize lazy loading**: Never use `loading="lazy"` on the LCP image. For standard below-the-fold images, `loading="lazy"` is sufficient to defer the request until the user scrolls near them. Avoid adding `fetchpriority="low"` to these images, as you want them to load at normal priority once the user scrolls to them. Reserve `fetchpriority="low"` for images that are technically "above the fold" but not initially visible (e.g., hidden carousel slides or mega menus). For these hidden images, it is acceptable to use `loading="lazy"` as well; the browser will handle the request timing while respecting the low priority.
5. **Prefer default priorities**: If an image should have normal loading priority, omit the `fetchpriority` attribute entirely rather than setting it to `auto`. This is a stylistic convention to keep your HTML cleaner while relying on the browser's native heuristics.

### Example code

```html
<!-- Elevate priority for the LCP image -->
<img src="/images/hero-lcp.jpg"
     alt="Main Banner"
     fetchpriority="high"
     width="800" height="400">

<!-- Deprioritize initially hidden images above the fold -->
<!-- Additionally use `loading="lazy"` if there are likely to be many images-->
 <div class="carousel">
     <img src="/images/gallery-alt.jpg"
          alt="Gallery Image 1"
          width="400" height="300">
     <img src="/images/gallery-alt.jpg"
          alt="Gallery Image 2"
          fetchpriority="low"
          loading="lazy"
          width="400" height="300">
<div>

<!-- Deprioritize images revealed only after user interaction -->
<img src="/images/mega-menu-promo.jpg"
     alt="Special Offer"
     fetchpriority="low"
     width="300" height="150">

<!-- Use lazy loading ALONE for standard below-the-fold images -->
<img src="/images/footer-logo.png"
     alt="Footer Logo"
     loading="lazy"
     width="120" height="60">

<!-- Omit fetchpriority for images with standard priority -->
<img src="/images/standard-image.jpg"
     alt="Standard Image"
     width="400" height="300">
```

### Best practices

- **MANDATORY**: Always apply `fetchpriority="high"` to the LCP image.
- **MANDATORY**: Only use `fetchpriority="high"` on at most 1-2 critical images to avoid network contention and diluting the priority boost.
- **MANDATORY**: Use `fetchpriority="low"` for images that are technically "above the fold" but initially hidden (e.g., hidden carousel slides, mega menu images).
- **MANDATORY**: **Do not** use `fetchpriority="low"` on standard below-the-fold images that are already using `loading="lazy"`. These images should load at normal priority once they enter the viewport.
- **RECOMMENDED**: Avoid using `fetchpriority="auto"`. If you want the default priority, omit the attribute entirely to keep your HTML clean.
- **DO NOT** combine `fetchpriority="high"` with `loading="lazy"`.
- **DO NOT** use the deprecated `importance` attribute. It has been replaced by `fetchpriority` and is not supported by any browser.
- **DO NOT** use the deprecated `loading="auto"` value. It was initially supported by Chrome but has been removed and is not supported by any browser.

### Fallback strategy

Baseline status for Fetch priority: Newly available. It's been Baseline since 2024-10-29.
Supported by: Chrome 103 (Jun 2022), Edge 103 (Jun 2022), Firefox 132 (Oct 2024), and Safari 17.2 (Dec 2023).

The `fetchpriority` attribute is a progressive enhancement for the `<img>` element. If a browser does not support it, the attribute is ignored, and the browser uses its default priority heuristics.

---


<a id="optimize-preload-priority"></a>

## Optimize preload priority

Preloading resources with `<link rel="preload">` signals to the browser that a resource will be needed soon. However, preloads inherit the default priority for the resource type and for images in particular this is low. Using `fetchpriority` allows you to refine this relative priority, in particular ensuring image preloads are preloaded with a high priority allowing them to start earlier and use get more bandwidth resources.

### How to implement

1. **Identify preload candidates**: Find resources that are not discovered early by the browser (e.g., video poster images or background images in CSS) but are essential for the page's appearance.
2. **Elevate critical image preloads**: For the LCP image or other critical images that are not prioritized by default, use `<link rel="preload" fetchpriority="high">` to ensure they are prioritized above other preloads. Note that fonts are already high priority by default.
3. **Deprioritize non-critical preloads**: For resources that aren't critical for the initial render (e.g., a background video or secondary fonts), use `<link rel="preload" fetchpriority="low">`.
4. **Coordinate with resource types**: Note that different `as` types have different default priorities; use `fetchpriority` to override these defaults when necessary.

### Example code

```html
<!-- Elevate priority for a video poster image that acts as the LCP candidate -->
<link rel="preload" href="/images/video-poster.jpg" as="image" fetchpriority="high">

<!-- Elevate priority for a critical LCP image that is hidden in CSS -->
<link rel="preload" href="/images/hero-background.jpg" as="image" fetchpriority="high">

<!-- Deprioritize a secondary font to avoid network contention -->
<link rel="preload" href="/fonts/secondary-font.woff2" as="font" type="font/woff2" fetchpriority="low" crossorigin>
```

### Best Practices

- **MANDATORY**: Only use `fetchpriority="high"` on at most 1-2 critical image preloads to avoid network contention and diluting the priority boost.
- **MANDATORY**: Use `fetchpriority="high"` on Largest Contentful Paint (LCP) images.
- **DO**: Limit the total number of preloads on a page to at most 2 images and 2-3 essential fonts to prevent bandwidth contention.
- **DO** use `fetchpriority="low"` for preloads that you want the browser to start early but not at the expense of critical resources (especially non-critical fonts).
- **DO** specify the `as` attribute correctly to ensure the preload will be used.
- **DO** prefer making critical resources (like LCP images) statically discoverable in HTML via `<img>` tags rather than relying on preloads for background images.
- **DO** ensure that font preloads always have the `crossorigin` attribute (even if same-origin).
- **DO NOT** use the deprecated `importance` attribute. It has been replaced by `fetchpriority`.

### Fallback strategy

Baseline status for Fetch priority: Newly available. It's been Baseline since 2024-10-29.
Supported by: Chrome 103 (Jun 2022), Edge 103 (Jun 2022), Firefox 132 (Oct 2024), and Safari 17.2 (Dec 2023).

The `fetchpriority` attribute on `<link rel="preload">` is a progressive enhancement. Browsers that do not support it will still preload the resource using their default priority for that resource type. To ensure compatibility, always provide correct `as` and `type` attributes.

---


<a id="optimize-script-priority"></a>

## Optimize script priority

Browsers assign default priorities to scripts based on where they appear in the document and whether they have attributes like `async` or `defer`. Using `fetchpriority` gives developers explicit control to ensure critical scripts load first, while non-essential scripts stay out of the way.

### How to implement

1. **Identify critical scripts**: Determine which scripts are essential for the page's core functionality or initial user interaction.
2. **Elevate critical async scripts**: For critical scripts loaded with `async` or `defer`, add the `fetchpriority="high"` attribute to ensure they are prioritized during the discovery phase.
3. **Deprioritize non-essential scripts**: For scripts that are not needed immediately (e.g., analytics, ads, or below-the-fold widgets), add `fetchpriority="low"` and ensure they have a `async`, `defer`, or `module` attribute to avoid blocking.
4. **Sequence parser-blocking scripts**: Use `fetchpriority="low"` on parser-blocking scripts at the end of the body to prevent them from contending for bandwidth with more critical resources.

### Example code

```html
<!-- Elevate the priority of the critical app logic -->
<script src="/js/app.js" async fetchpriority="high"></script>

<!-- Deprioritize non-essential tracking scripts -->
<script src="/js/tracker.js" async fetchpriority="low"></script>

<!-- Deprioritize late-body scripts to favor critical images or CSS -->
<script src="/js/legacy-widgets.js" fetchpriority="low"></script>
```

### Best Practices

- **MANDATORY**: Only use `fetchpriority="high"` on at most 1-2 critical scripts to avoid network contention and diluting the priority boost.
- **DO** use `fetchpriority="high"` specifically for `async` scripts that are known to be critical for Interaction to Next Paint (INP).
- **DO** deprioritize scripts that are not required for the initial user experience using `fetchpriority="low"`.
- **DO NOT** use `fetchpriority` on every script tag; it should only be used to change the browser's default heuristic when it is known to be sub-optimal.
- **DO NOT** use the deprecated `importance` attribute. It has been replaced by `fetchpriority`.

### Fallback strategy

Baseline status for Fetch priority: Newly available. It's been Baseline since 2024-10-29.
Supported by: Chrome 103 (Jun 2022), Edge 103 (Jun 2022), Firefox 132 (Oct 2024), and Safari 17.2 (Dec 2023).

The `fetchpriority` attribute is a progressive enhancement. Browsers that do not support it will ignore the attribute and use their internal scheduling logic without error. No explicit feature detection or fallback logic is required for basic usage.

---


<a id="out-of-order-html-streaming"></a>

## Out-of-Order (OOO) HTML Streaming

Out-of-Order (OOO) HTML Streaming (also known as Declarative Partial Updates) is an alternative to the traditional "top-to-bottom" linear processing of HTML. It allows developers to define placeholders earlier in a document and "patch" them with content that arrives later in the same network stream, or via new imperative JavaScript streaming APIs.

### Quick Overview

The feature consists of two primary mechanisms:

1. **Declarative Patching (HTML-based)**: Uses new processing instructions (`<?marker>`, `<?start>`, `<?end>`) and `<template for>` to swap content in the DOM as it streams in from the server.
2. **Imperative setting and streaming (JS-based)**: A suite of new methods (e.g., `streamHTML()`, `setHTMLUnsafe()`) that allow setting of HTML or piping readable streams directly into DOM elements with native performance and optional script execution.

### Best Practices

* **Prioritize Above-the-Fold Content**: Stream critical UI (header, hero, primary navigation, primary content) first. Use placeholders for "expensive" or lower priority components like comments, ads, or related content.
* **Implement Native Loading States**: Use the `<?start>` and `<?end>` markers to wrap fallback content. The browser automatically replaces everything between these markers when the corresponding `<template for>` arrives.
* **Minimize Cumulative Layout Shift (CLS)**: Always provide stable dimensions for placeholders. If the final content size is unknown, use skeleton screens or CSS `aspect-ratio` to reserve space and prevent jarring shifts.

### Accessibility Considerations

Be mindful that out-of-order updates can confuse screen reader users, people with cognitive impairments, and people who do not use a mouse or touch to interact with page content. In particular, make sure that focus is not lost if a placeholder containing the active element is replaced.

Additionally, and particularly when contents take a subjectively long time to stream, it may be necessary to provide text-based progress information, such as a "Loading..." notification, wrapped in a live region to prevent people from thinking that the page is "broken".

However, while it is tempting to inform them about every change to page content while it is being streamed, too many notifications can be disruptive and irritating, even when implemented with the best intentions. In particular:

* MANDATORY: Only apply the live region markup to the container for the text that indicates progress. Do not wrap the entire content in a live region, as this will cause screen readers to announce the full "patched" content when streaming is complete, which can overwhelm screen reader users.
* MANDATORY: Do not use `role="alert"` for conveying progress information. Some screen readers such as NVDA will announce the term "Alert" before announcing the live region text, which can be irritating for screen reader users, particularly when the related content doesn't represent an alert.

To decide on the best approach, be mindful of the type of content that is being streamed, and the types of components that are being populated by the streaming content.

For example, consider the following use cases.

1. **A dashboard-type user interface made up of several panels:** The content for each panel is opened in stages before the user can interact with the main content section as a whole, and - for some panels - it takes some time for some content to load, often up to a minute or more. Here, a live region-based notification is necessary. Apply the `aria-busy` attribute with a value of `true` to the container for the affected panels so that screen reader users are aware that the contents are not ready for interaction. This attribute should then be set to `false` when the streaming is complete.
   * MANDATORY: Do not nest the live region-based notification inside panels with `aria-busy="true"`, as this will prevent screen readers announcing the live region until after all of the content has been loaded.
   * MANDATORY: Focus must remain where it is while content is loading; it must not move to the content during the loading process or when loading is complete.
2. **A single page application:** An app is made up of a single HTML document. Rather than open a new page when a link is activated, the existing page content is automatically replaced with new content via streaming. Unless there is a delay due to the streaming content taking time to render, a live region-based notification is unnecessary. However, focus should move to the start of the new content when streaming is complete.
3. **A product page where content is streamed as the user scrolls the page:** When the page loads, the user is presented with a list of 10 products. As they scroll the page, additional products are added to the list via streaming. There is a short delay to allow the streaming content to load, during which time a "Loading additional products..." message is displayed and then replaced with the new content. Similarly to the first use case, this message should be wrapped in a live region, the `aria-busy` attribute should be applied to the container for the updating content (being reset to `aria-busy="false"` when the content is fully loaded), and focus should remain where it is and not move to the new content.
4. **A mega menu with a submenu whose content is rendered via streaming:** Whether the submenu content is streamed out-of-order while still collapsed or streamed almost immediately when expanded, it can be interacted with in the same way as if it weren't streamed. Here, the impact on screen reader users is negligible, so there is no need for a live region or any additional focus management.
5. **A profile widget that is added to the header after an API call is made to check the current status:** On initially loading the page, a "Login" link is displayed at the right-hand side of the header. If the user is already logged in, this is immediately replaced with a profile menu button. For such users, the change is barely noticeable. Like in the previous use case, there is no need to include a live region-based notification, nor should focus be moved to the new content.

### Implementation Details

#### 1. Declarative HTML Markers

The browser looks for specific processing instructions to identify where content should be patched.

```html
<!-- A simple insertion point -->
<div id="sidebar">
  <?marker name="dynamic-comments">
</div>

<!-- A replacement range with loading state -->
<main>
  <?start name="main-content">
    <div class="skeleton" role="status">Loading main content...</div>
  <?end>
</main>

... (other content) ...

<!-- Later in the same stream, provide the content -->
<template for="dynamic-comments">
  <div class="comments">...</div>
</template>

<template for="main-content">
  <article>
    <h1>The Real Content</h1>
    <p>This replaces the skeleton div automatically.</p>
  </article>
</template>
```

Once a `<template>` replaces an insertion point, that insertion point no longer exists, and can not be reused. However, a `<template>` may contain insertion points that can be used later in the stream.

```html
 <?start name="replaced-content">
  <div class="skeleton">
<?end>
<!-- Later in the same stream, provide initial content -->
<template for="replaced-content">
  <?start name="replaced-content">
    <div>Quickly computed result</div>
  <?end>
</template>
<!-- Later in the same stream, provide full content -->
<template for="replaced-content">
  <?start name="replaced-content">
    <div>Full result</div>
  <?end>
</template>
```

#### 2. Imperative JS Streaming

The browser provides a suite of 24 methods (6 actions, each with 4 variations) to update the DOM either statically (from a string) or via a stream.

##### API Reference Matrix

| Action | Static (Safe) | Streaming (Safe) | Static (Unsafe) | Streaming (Unsafe) |
| :--- | :--- | :--- | :--- | :--- |
| **Set** | `setHTML()` | `streamHTML()` | `setHTMLUnsafe()` | `streamHTMLUnsafe()` |
| **Replace** | `replaceWithHTML()` | `streamReplaceWithHTML()` | `replaceWithHTMLUnsafe()` | `streamReplaceWithHTMLUnsafe()` |
| **Before** | `beforeHTML()` | `streamBeforeHTML()` | `beforeHTMLUnsafe()` | `streamBeforeHTMLUnsafe()` |
| **Prepend** | `prependHTML()` | `streamPrependHTML()` | `prependHTMLUnsafe()` | `streamPrependHTMLUnsafe()` |
| **Append** | `appendHTML()` | `streamAppendHTML()` | `appendHTMLUnsafe()` | `streamAppendHTMLUnsafe()` |
| **After** | `afterHTML()` | `streamAfterHTML()` | `afterHTMLUnsafe()` | `streamAfterHTMLUnsafe()` |

##### Key Concepts

* **Safe vs. Unsafe**: 
  * **Safe** methods (e.g., `setHTML()`) use a built-in sanitizer by default to strip potentially dangerous content like `<script>` tags. You can pass a custom `Sanitizer` object in the options to apply in addition to the default sanitizer.
  * **Unsafe** methods (e.g., `setHTMLUnsafe()`) do not sanitize by default, but you can still pass a custom `Sanitizer`. To allow scripts to execute in the new content, you must explicitly pass `{ runScripts: true }` in the options. **IMPORTANT**: Only use unsafe methods with trusted content where safe methods would not work.
* **Static vs. Streaming**:
  * **Static** methods take a string (or `TrustedHTML`) and apply it immediately.
  * **Streaming** methods return a `WritableStream`. This allows you to pipe content (e.g., from a `fetch` response) directly into the DOM, and the browser will render it incrementally as chunks arrive.

##### Example: Streaming a Fetch Response

You can pipe fetch responses directly into the DOM without manual chunk handling.

```javascript
const main = document.querySelector('main');
const response = await fetch('/api/partial-update');

// Pipe the stream directly into the element
await response.body
  .pipeThrough(new TextDecoderStream())
  .pipeTo(main.streamHTMLUnsafe({ runScripts: true }));

// Or use the `textStream()` convenience method which streams directly without needing the intermediate `TextDecoderStream()` step
await response
  .textStream()
  .pipeTo(main.streamHTMLUnsafe({ runScripts: true }))
```

### Use Case Reference Matrix

* **Island Architecture**: Hydrate independent interactive components on top of static HTML without a full framework runtime.
* **Deferred "Expensive" Blocks**: Deliver the shell of a page immediately and stream database-heavy components as they become available.
* **Single Page Application (SPA) Updates**: Stream large UI transitions in SPAs using `streamHTML()` instead of waiting for a full JSON payload and manual DOM construction.

### Anti-Patterns & Warnings (DO NOT DO THIS)

* **Do not use OOO streaming for everything.** Over-fragmenting a page can increase the complexity of the stream and potentially delay content if the browser spends too much time patching small nodes.
* **Do not ignore Trusted Types.** When using `*Unsafe` methods in environments with Trusted Types enforced, ensure you are passing a sanitized policy object if required.
* **Do not assume script execution order.** Scripts inside a `<template for>` will execute as soon as they are patched into the document. Do not rely on them executing in a specific sequence relative to other deferred templates.
* **Do not use without a polyfill strategy.** Ensure you have a fallback or use polyfills (`html-setters-polyfill` and `template-for-polyfill`) to support your required browsers until this feature becomes Baseline.

### Fallback strategies

Browser support for <template for>: Limited availability.
Supported by: Chrome 150 (Jun 2026) and Edge 150 (Jul 2026).
Unsupported in: Firefox and Safari.

Browser support for HTML setter methods: Limited availability.
Supported by: Chrome 157 (Nov 2026) and Edge 157 (Nov 2026).
Unsupported in: Firefox and Safari.

Browser support for HTML streaming setters: Limited availability.
Supported by: Chrome 157 (Nov 2026) and Edge 157 (Nov 2026).
Unsupported in: Firefox and Safari.

Browser support for HTML processing instructions: Limited availability.
Supported by: Chrome 150 (Jun 2026) and Edge 150 (Jul 2026).
Unsupported in: Firefox and Safari.

You can use polyfills like `template-for-polyfill` and `html-setters-polyfill` to emulate the API surface for non-supporting browsers.

Browsers without `html-processing-instructions` support parse `<?marker>`, `<?start>`, and `<?end>` as comments. `template-for-polyfill` still recognizes these comments as markers, so keep the same processing instruction syntax for all browsers. Do not rewrite the markers as HTML comments or elements for non-supporting browsers.

---


<a id="performance"></a>

## Performance

### Critical Rendering Path (CRP) Optimization

The Critical Rendering Path dictates how quickly the browser converts HTML, CSS, and JavaScript into painted pixels. 

#### DOs
*   **DO inline critical CSS**: Extract styles necessary for above-the-fold content and inject them directly into the HTML `<head>`. Defer the rest of the stylesheet.
*   **DO use `async` or `defer` for all non-critical scripts**: Prevent JavaScript from blocking the DOM parser. Use `defer` for scripts that depend on the DOM or each other, and `async` for independent scripts. `type="module"` is preferred for modern JavaScript and is deferred by default so no need to have an explicit `defer` attribute but you can use `async` on independent module scripts.
*   **DO split CSS by media queries**: Use the `media` attribute on `<link>` tags so the browser downloads unused stylesheets (e.g., print styles or desktop styles on mobile) without blocking the render.
*   **DO utilize resource hints**: Add `preconnect` or `dns-prefetch` for essential third-party domains (e.g., font foundries or API endpoints) to establish early TLS handshakes.

#### DON'Ts
*   **DON'T use `@import` in CSS**: This creates sequential request chains that delay the CSS Object Model (CSSOM) construction.
*   **DON'T place large, non-critical JavaScript in the `<head>`**: This halts DOM construction until the script is downloaded, parsed, and executed.
*   **DON'T load invisible or unreachable CSS/JS**: Ensure build tools apply tree-shaking and CSS minification to drop unreachable code before deployment.

#### Code Examples

**HTML: Deferring Non-Critical CSS & Scripts**
```html
<!-- Inline critical styles directly in head -->
<style>
  body { margin: 0; font-family: system-ui; }
  .hero { min-height: 100vh; }
</style>

<!-- Defer non-critical CSS -->
<link rel="preload" href="non-critical.css" as="style" onload="this.onload=null;this.rel='stylesheet'">
<noscript><link rel="stylesheet" href="non-critical.css"></noscript>

<!-- Load CSS conditionally based on viewport -->
<link rel="stylesheet" href="mobile.css" media="(max-width: 768px)">

<!-- Defer JavaScript execution -->
<script defer src="app-bundle.js"></script>
```

#### The Resource Hint Navigator

| Hint | Tool Use Case | Example |
| :--- | :--- | :--- |
| `preconnect` | Resolve TLS/DNS for known third-party APIs | API endpoints, font services |
| `dns-prefetch` | Lean fallback for non-critical third-party origins | Ad servers, analytics fallbacks |
| `preload` | Same-origin asset needed *now* for rendering | Hero images, render-blocking fonts |
| `prefetch` | Assets needed for next-page navigation | Next-page bundle, detail views |

**Single-Sentence Mental Model**: "Preconnect for domains, Preload for viewport, Prefetch for futures."

### Largest Contentful Paint (LCP) & Resource Fetching

LCP measures the time required to render the largest visible text or image block within the viewport. Optimize LCP by prioritizing visible elements and prepolishing.

#### DOs
*   **DO declare the LCP image in standard HTML**: Ensure LCP images are present in the raw HTML response so the preload scanner discovers it immediately. This can be via an `<img>` element (preferred) or a `<link rel="preload" as="image">` (where the image resource is loaded due to JavaScript or CSS). Avoid relying on JavaScript or CSS to be the only source of the image resource.
*   **DO use `fetchpriority="high"` on the LCP images**: Images are not downloaded initially while the browser prioritizes render-blocking resources like CSS and JavaScript and can perform layout to discover if the images are in the viewport or not. Use `fetchpriority="high"` to signal to the browser's heuristic engine to start downloading the LCP image earlier. This should be on the `<img>` element (`<img fetchpriority="high">`) and any preload (`<link rel="preload" as="image" fetchpriority="high">`).
*   **DO use `fetchpriority="low"` to demote competing elements that are not in the initial viewport**: Lower the priority of large images or carousels that are *not* the primary LCP element and do *not* appear in the initial viewport, but may still be downloaded if near the viewport or hidden with CSS (for example `overflow:scroll` for carousels). Images with `fetchpriority="low"` will still be downloaded but start after higher-priority resources the browser has queued.
*   **DO use `loading="lazy"` to avoid loading competing elements that are far out of the initial viewport**: Images, iframes, and video and audio media which are well outside of the viewport should be lazy-loaded to avoid fetching these at all. Images with `loading="lazy"` will not be downloaded at all when well outside the viewport but will download when in, or near, the viewport (depending on browser heuristics and connection settings),.

#### DON'Ts
*   **DON'T lazy-load the LCP image**: Never apply `loading="lazy"` to above-the-fold images. This purposefully delays the fetch until layout calculation is complete, severely degrading LCP.
*   **DON'T overuse `fetchpriority="high"`**: Prioritization is a zero-sum mechanism. Elevating too many resources creates network contention and negates the benefit.
*   **DON'T implement complex JavaScript loaders for the hero section**: Client-side rendering of the LCP element introduces substantial request chains (HTML -> JS -> Execution -> Image Request).

#### Code Examples

**HTML: LCP Image Optimization**
```html
<!-- Standard LCP Image -->
<img 
  src="/images/hero.webp" 
  alt="Hero Product" 
  fetchpriority="high" 
  width="1200" 
  height="600"
>

<!-- Preloading a CSS-based LCP background -->
<link rel="preload" as="image" href="/images/bg-hero.webp" fetchpriority="high" type="image/webp">

<!-- Demoting an offscreen non-LCP carousel image -->
<img src="/images/carousel-2.webp" fetchpriority="low" loading="lazy" alt="Slide 2">
```

### Interaction to Next Paint (INP) & Main Thread Unblocking

INP measures the latency of all interactive events across the page's lifecycle. Poor INP is caused by long-running JavaScript tasks blocking the main thread. 

#### DOs
*   **DO break up long tasks**: Any JavaScript execution exceeding 50ms should be split. Yield to the main thread frequently so the browser can process pending user inputs.
*   **DO use `scheduler.yield()` with a fallback**: Utilize the modern `scheduler.yield()` API to place task continuations at the *front* of the queue, falling back to `setTimeout` wrapped in a Promise for unsupported browsers.
*   **DO debounce or throttle rapid event listeners**: Limit the execution frequency of handlers attached to `scroll`, `resize`, or rapid `input` events.
*   **DO separate UI updates from heavy computations**: Update the UI synchronously to provide immediate visual feedback, then push background processing to a Web Worker or deferred task.

#### DON'Ts
*   **DON'T rely solely on `setTimeout(..., 0)` for continuous yielding**: Standard `setTimeout` places continuations at the *back* of the task queue, potentially causing long delays if other tasks are pending. Use `scheduler.yield()` where available.
*   **DON'T cause layout thrashing**: Avoid interleaving DOM reads (`offsetHeight`, `getBoundingClientRect`) and writes (`style.height`) within the same loop. Batch DOM reads, then batch DOM writes.
*   **DON'T block the thread with recurring timers**: Avoid heavy polling with `setInterval` that starves the main thread.

#### Code Examples

**JS: `scheduler.yield` Polyfill and Usage**
```javascript
// Polyfill for yielding to main thread
async function yieldToMain() {
  if ('scheduler' in window && 'yield' in scheduler) {
    return await scheduler.yield();
  }
  return new Promise(resolve => setTimeout(resolve, 0));
}

// Processing a large array without blocking user input
async function processLargeList(items) {
  for (let i = 0; i < items.length; i++) {
    processItem(items[i]);
    
    // Yield every 50 iterations to allow rendering/interaction
    if (i % 50 === 0) {
      await yieldToMain();
    }
  }
}
```

#### Main Thread Task Slicing Heuristic

**The 50ms Rule for INP**:
- **< 50ms**: Execute synchronously.
- **50ms - 250ms**: Slice tasks and yield with `scheduler.yield()`.
- **> 250ms**: Offload to a Web Worker.

### Third-Party Script Management

Third-party scripts (analytics, ads, chat widgets) are the primary source of main thread congestion.

#### DOs
*   **DO avoid third-party scripts blocking main content**: Use `defer` with all third-party scripts unless critical to the page load and load them in the footer of the page, rather than the `<head>`.
*   **DO self-host critical third-party dependencies**: Reduce DNS lookups and enforce custom `Cache-Control` logic by hosting third-party libraries on the origin domain.

#### Code Examples

**HTML: Third-Party Script Execution**
```html
<!-- 1. Place third-party scripts near the end of the page with the defer attribute -->
<script defer src="https://www.example.com/third-party.js"></script>
```

### CSS Rendering & Containment Optimization

Rendering involves Layout, Style, Paint, and Compositing calculations. CSS Containment limits the scope of these calculations which is useful on large, complex pages where such calculations can cause performance problems.

#### DOs
*   **DO use `content-visibility: auto` on off-screen sections on large, complex pages**: Instruct the browser to skip layout and paint calculations for entire subtrees until they approach the viewport.
*   **DO pair `content-visibility` with `contain-intrinsic-size`**: Prevent layout shifts and scrollbar jumping by providing a placeholder height/width for unrendered containers.
*   **DO derive `contain-intrinsic-size` from the content**: When setting `contain-intrinsic-size` use the `auto` keyword and a value that's derived from what is known about the contents (i.e. text size, spacing, size of graphics, character count). Preferably use units such as `rem`, `lh`, `cap`, or `ch` that match values used for the elements within the contents rather than `px`. If the content for items in a group is not consistently sized, then use an average size.
*   **DO apply explicit CSS containment (`contain`)**: For isolated UI components (like modals or widgets), use `contain: layout style paint` to prevent internal changes from triggering page-wide reflows.

#### DON'Ts
*   **DON'T apply `content-visibility: auto` on smaller, simpler pages**: The gains will be negligible and there are risks of side effects with content jumping.
*   **DON'T apply `content-visibility: auto` to above-the-fold content**: The browser will still evaluate it, but forcing it through the containment engine unnecessarily adds slight overhead to visible elements.
*   **DON'T overuse `will-change` globally**: Indiscriminately applying `will-change: transform` to multiple elements consumes excessive VRAM, causing GPU crashes or sluggish rendering.
*   **DON'T forget accessibility when hiding elements**: `content-visibility: auto` keeps elements in the DOM for screen readers. If content should be truly hidden from assistive technology when off-screen, manage `aria-hidden` attributes manually.

#### Code Examples

**CSS: Content Visibility and Containment**
```css
/* Optimize a long list of articles below the fold */
.article-list-item {
  content-visibility: auto;
  contain-intrinsic-size: auto 600px; /* Provides a 600px placeholder */
}

.row {
  --row-gap: .4rem;
  --title-height: 1lh;
  --description-height: 0.85lh;

  display: grid;
  row-gap: var(--row-gap);
  content-visibility: auto;
  /* The sum of the title height, row gap, and description height should be the size of the contents when skipped for rendering. */
  contain-intrinsic-block-size: auto calc(var(--title-height) + var(--row-gap) + var(--description-height));
}

/* Scope a complex widget to prevent layout thrashing */
.isolated-widget {
  contain: layout style paint;
}

/* Hardware accelerate an animation only on hover */
.interactive-button:hover {
  will-change: transform;
  transform: scale(1.05);
}
```

### Modern Image & Media Optimization

Images typically represent the largest payload on a given web page. Optimization requires format negotiation, responsive sizing, and layout stabilization.

#### DOs
*   **DO serve modern formats (AVIF / WebP / JPEG XL)**: Use the `<picture>` element to offer AVIF or JPEG XL (best compression), falling back to WebP, and finally JPEG/PNG for legacy browsers.
*   **DO apply explicit `width` and `height` attributes**: Setting native attributes allows the browser to compute the aspect ratio immediately, reserving space and eliminating CLS. Image dimensions may be set either as HTML attributes or CSS properties.
*   **DO utilize `loading="lazy"` on all below-the-fold images**: Utilize native browser lazy loading to defer network requests for images outside the initial viewport.
*   **DO implement responsive images with `srcset` and `sizes`**: Serve tailored resolutions based on screen density and viewport width to prevent mobile devices from downloading desktop-sized images.

#### DON'Ts
*   **DON'T lazy load above-the-fold images**: This directly harms LCP. Visible images must use `loading="eager"` (the default).
*   **DON'T delete necessary dimensions**: Failing to specify width/height on lazy loaded images causes layout shifts.
*   **DON'T omit the `sizes` attribute when using `srcset`**: Without `sizes`, the browser assumes `100vw` and downloads the largest available image.

#### Code Examples

**HTML: Comprehensive Responsive Image Component**
```html
<picture>
  <!-- Modern Formats with Source Negotiation -->
  <source type="image/avif" srcset="hero-400w.avif 400w, hero-800w.avif 800w" sizes="(max-width: 600px) 100vw, 50vw">
  <source type="image/webp" srcset="hero-400w.webp 400w, hero-800w.webp 800w" sizes="(max-width: 600px) 100vw, 50vw">
  
  <!-- Fallback + Dimensions + Priority for Above-The-Fold -->
  <img 
    src="hero-800w.jpg" 
    alt="Descriptive text" 
    width="800" 
    height="600"
    fetchpriority="high"
    loading="eager"
  >
</picture>

<!-- Below-The-Fold Image -->
<img 
    src="footer-icon.png" 
    alt="Footer Logo" 
    width="100" 
    height="100"
    loading="lazy"
>

<!-- DO: Use native lazy loading for below the fold iframes -->
<iframe src="https://example.com/map" width="800" height="600" loading="lazy" title="Example Map"></iframe>
```

### Service Workers & Caching Strategies

Client-side caching via Service Workers allows applications to bypass the network entirely, serving resources from disk/memory.

#### DOs
*   **DO use a `CacheFirst` strategy for static, versioned assets**: Immutable files (fonts, JS/CSS bundles with hash strings) should be served directly from the cache to guarantee instant loading.
*   **DO use `StaleWhileRevalidate` for dynamic, non-critical resources**: For API calls where slight staleness is acceptable, serve immediately from cache while silently updating the cache in the background.
*   **DO implement a `NetworkFirst` strategy for HTML documents**: Ensure the user always receives the latest application shell and manifest, falling back to cache only if offline.
*   **DO restrict cache sizes and expiry**: Use expiration plugins to prevent the Service Worker from exhausting the device's storage quota.

#### DON'Ts
*   **DON'T cache opaque responses blindly**: Responses from third-party domains lacking CORS headers are "opaque". Caching them heavily consumes quota and fails silently. Only cache them using `NetworkFirst` or `StaleWhileRevalidate`.
*   **DON'T cache POST requests**: Service workers cannot cache non-GET requests natively. Implement background sync queues for offline submissions.
*   **DON'T bypass versioning**: Failing to update asset hashes/versions will trap users in infinite cache loops.
*   **DON'T use `Cache-Control: no-store` for non-sensitive resources**: This directive prevents the browser from storing the page in the **Back-Forward Cache (bfcache)**, leading to significantly slower perceived performance. Use it only for truly private data, and use `Cache-Control: no-cache` or `Cache-Control: max-age=0` for pages that simply need to serve up-to-date content.

#### Code Examples

**JS: Service Worker Caching via Workbox**
```javascript
import { registerRoute } from 'workbox-routing';
import { CacheFirst, StaleWhileRevalidate, NetworkFirst } from 'workbox-strategies';
import { ExpirationPlugin } from 'workbox-expiration';
import { CacheableResponsePlugin } from 'workbox-cacheable-response';

// 1. HTML Documents: Network First
registerRoute(
  ({ request }) => request.mode === 'navigate',
  new NetworkFirst({ cacheName: 'pages-cache' })
);

// 2. Static Assets (JS, CSS, Fonts): Cache First
registerRoute(
  ({ request }) => ['style', 'script', 'font'].includes(request.destination),
  new CacheFirst({
    cacheName: 'static-resources',
    plugins: [
      new CacheableResponsePlugin({ statuses: [0, 200] }),
      new ExpirationPlugin({ maxEntries: 50, maxAgeSeconds: 30 * 24 * 60 * 60 })
    ]
  })
);

// 3. API Responses: Stale While Revalidate
registerRoute(
  ({ url }) => url.pathname.startsWith('/api/v1/content'),
  new StaleWhileRevalidate({
    cacheName: 'api-cache',
    plugins: [
      new CacheableResponsePlugin({ statuses: [0, 200] })
    ]
  })
);
```

### Web Fonts Optimization

Web fonts are a common source of render blocking. Optimizing them reduces the Flash of Invisible Text (FOIT) and speeds up initial rendering.

#### DOs
*   **DO preload critical fonts**: Use `<link rel="preload" as="font" type="font/woff2" crossorigin>` for fonts seen above the fold. Do include the `crossorigin` attribute for all fonts (even same origin fonts).
*   **DO subset fonts**: Trim font weights and glyph variations to include only the characters your application requires.

#### DON'Ts
*   **DON'T preload all fonts**: Over-preloading leads to network contention that starves other critical assets.
*   **DON'T use `fetchpriority="high"` on fonts**: Fonts are loaded with a high priority by default so there is no need to specify `fetchpriority="high"`.

#### Code Examples

**CSS: Font Loading Face**
```css
@font-face {
  font-family: 'Modern Sans';
  src: url('/fonts/modern-sans.woff2') format('woff2');
}
```

**HTML: Critical Font Preload**
```html
<!-- Always use crossorigin for fonts even if on the same origin -->
<link rel="preload" href="/fonts/modern-sans.woff2" as="font" type="font/woff2" crossorigin>
```

### Video Performance & Metrics

Video payloads are among the heaviest assets. Optimization focuses on reducing bandwidth stall and preserving Cumulative Layout Shift (CLS) stability.

#### DOs
*   **DO specify explicit `width` and `height` attributes**: Setting native dimensions reserves layout space and prevents CLS.
*   **DO provide a `poster` image fallback**: Display a lightweight image placeholder while the video buffers to improve perceived performance.
*   **DO use `<link rel="preload" as="image" fetchpriority="high">` for poster images where the video is the LCP element**: This ensures the image is downloaded as quickly as possible.
*   **DO use `preload="none"` for non-critical videos**: Delay bandwidth consumption for below-the-fold or non-autoplaying videos.
*   **DO serve modern formats via source negotiation**: Offer WebM (better compression ratio) alongside standard MP4 formats.
*   **DO use `loading="lazy"` for offscreen videos**: Lazy-loading videos allow `poster` and `preload` downloads to be deferred until the video is in or near the viewport.

#### DON'Ts
*   **DON'T auto-play video files blindly**: Rely on user intent or use progressive enhancement streams.
*   **DON'T auto-play large video files at all**: Rely on user intent before downloading large files.

#### Code Examples

**HTML: Accessible and Dynamic Video Loader**
```html
<video 
  controls 
  width="1200" 
  height="675"
  poster="/images/video-poster.webp" 
  preload="none"
  loading="lazy"
>
  <source src="/videos/intro.webm" type="video/webm">
  <source src="/videos/intro.mp4" type="video/mp4">
  <!-- Include accessibility tracks -->
  <track src="/video-caps.vtt" kind="captions" srclang="en" label="English">
</video>
```

### JavaScript Code-Splitting

Heavy monolithic bundles block main thread parse times on low-end devices. Splitting ensures we only download bytes required for the immediate viewport.

#### DOs
*   **DO use dynamic imports**: Split routes or heavy UI libraries using standard `import()` specifications.
*   **DO configure bundler asset chunking**: Use Vite or Webpack rollup directives to split third-party vendors from runtime application logic.

#### DON'Ts
*   **DON'T ship a single, enormous `app.js` bundle**: It increases parse time and memory consumption for initial views.

#### Code Examples

**JS: Route based Dynamic Splitting**
```javascript
// Dynamic import of heavy module only when button is clicked
document.getElementById('heavy-btn').addEventListener('click', async () => {
  const { heavyFunction } = await import('./heavy-module.js');
  heavyFunction();
});
```

---


<a id="resolution-optimized-pseudo-elements"></a>

## Resolution Optimized Pseudo Elements

Using resolution-optimized images in CSS pseudo-elements (like `::before` or `::after`) allows you to add decorative icons or structural graphics without cluttering your HTML with extra DOM nodes. By combining pseudo-elements with the `image-set()` CSS function, you can provide the browser with multiple formats (such as AVIF or WebP) and resolutions (like `1x` and `2x`). The browser will automatically choose the most optimal image for the user's device capabilities.

#### Implementation

You can use the `image-set()` function directly within the `content` property of a pseudo-element, or within its `background-image` property (while setting `content: ""`). Note that while providing both the image format via `type()` and the resolution (like `1x` or `2x`) yields the best results, both of these arguments are optional.

```css
.icon-button::before {
  /* Using image-set directly in the content property */
  /* MANDATORY: Always order your formats from most optimized (AVIF) to least optimized (JPEG/PNG). 
     The browser will stop at the first supported format. */
  content: image-set(
    url("icon.avif") type("image/avif") 1x,
    url("icon-2x.avif") type("image/avif") 2x,
    url("icon.webp") type("image/webp") 1x,
    url("icon-2x.webp") type("image/webp") 2x,
    url("icon.png") type("image/png") 1x,
    url("icon-2x.png") type("image/png") 2x
  );
  
  display: inline-block;
  margin-right: 8px;
  vertical-align: middle;
}
```

#### Fallback strategies

Baseline status for image-set(): Widely available. It's been Baseline since 2023-09-18.
Supported by: Chrome 113 (May 2023), Edge 113 (May 2023), Firefox 89 (Jun 2021), and Safari 17 (Sep 2023).

For older browsers that do not support the `image-set()` function, you **MUST** provide a standard image declaration *before* the `image-set()` rule. This progressive enhancement strategy relies on CSS's cascading nature: unsupported rules are ignored.

```css
.icon-button::before {
  /* MANDATORY: Fallback for browsers that do not support image-set() */
  content: url("icon.png");
  
  /* Modern browsers will apply this and override the fallback */
  content: image-set(
    url("icon.avif") type("image/avif") 1x,
    url("icon-2x.avif") type("image/avif") 2x,
    url("icon.png") type("image/png") 1x,
    url("icon-2x.png") type("image/png") 2x
  );
}
```

---


<a id="schedule-tasks-by-priority"></a>

## Schedule Tasks By Priority

When building complex web applications, tasks have different levels of urgency. Completing tasks for the current view is more important than sending analytics or prefetching assets. The Prioritized Task Scheduling API (`scheduler.postTask()` and `TaskController`) lets you schedule, reprioritize, and cancel work across priority levels so the main thread stays responsive to user input.

`scheduler.postTask()` controls when tasks *start* relative to each other, but a single callback running longer than 50ms still blocks the main thread once started. To split long-running work inside a task—while preserving its priority and `TaskSignal`—call `await scheduler.yield()` periodically inside the callback (see `break-up-long-tasks` (via `npx -y modern-web-guidance@latest retrieve "break-up-long-tasks"`)).

#### Scheduling tasks by priority

Use `scheduler.postTask()` to schedule tasks with one of three priorities:
- `user-blocking`: Tasks that block user interaction (e.g., input handling, critical rendering).
- `user-visible`: Tasks visible to the user but not blocking (default).
- `background`: Tasks that are not time-critical (e.g., analytics, background indexing, prefetching).

```javascript
// Schedule a high-priority task that blocks user interaction
scheduler.postTask(() => {
  // DO: Handle critical updates that impact user interaction
  handleCriticalUpdate();
}, { priority: 'user-blocking' });

// Schedule a default priority task
scheduler.postTask(() => {
  // DO: Render non-critical content that is visible to the user
  renderSecondaryContent();
}); // Defaults to 'user-visible'

// Schedule a low-priority background task
scheduler.postTask(() => {
  // DO: Perform heavy background work that is not time-critical
  sendAnalytics();
}, { priority: 'background' });
```

#### Aborting or reprioritizing tasks with `TaskController`

Optional: When queued work may become stale or change urgency (such as aborting background indexing on navigation or promoting a prefetched view when opened), create a `TaskController` and pass `controller.signal` to `scheduler.postTask()`:

```javascript
const controller = new TaskController({ priority: 'background' });

// Omit `priority` here—passing an explicit `priority` alongside `signal`
// overrides `controller.signal` and ignores `controller.setPriority()`.
const taskPromise = scheduler.postTask(async () => {
  await buildSearchIndex();
}, { signal: controller.signal });

// Promote if the user interacts immediately, or call controller.abort() to cancel
controller.setPriority('user-blocking');
```

#### Fallback strategies

Browser support for Scheduler API: Limited availability.
Supported by: Chrome 129 (Sep 2024), Edge 129 (Sep 2024), and Firefox 142 (Aug 2025).
Unsupported in: Safari.

If your Baseline target does not support the Prioritized Task Scheduling API and your application relies on multi-tier priority ordering (`user-blocking`, `user-visible`, `background`) or `TaskController.setPriority()`, conditionally load `scheduler-polyfill` via dynamic `import()` so supported browsers pay zero bundle cost:

```javascript
// MANDATORY: Feature-detect scheduler.postTask and load the polyfill only when missing
if (!('scheduler' in window && 'postTask' in window.scheduler)) {
  await import('scheduler-polyfill');
}

// Safe to use scheduler.postTask and TaskController in all browsers
scheduler.postTask(() => {
  sendAnalytics();
}, { priority: 'background' });
```

If you only use `scheduler.postTask()` to push non-urgent background work off the current turn and do not need cross-task priority reordering or dynamic `setPriority()`, you can avoid an external dependency and degrade gracefully to `setTimeout(callback, 0)` when `scheduler.postTask` is unavailable (checking `signal?.aborted` before running if passing an `AbortSignal`).

---
