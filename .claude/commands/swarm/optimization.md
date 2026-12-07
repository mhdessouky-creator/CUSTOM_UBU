# Optimization Swarm Strategy

## Purpose
Performance optimization through specialized analysis.

## Activation

### Using MCP Tools
```javascript
// Initialize optimization swarm
mcp__plugin_ruflo-core_ruflo__swarm_init({
  "topology": "mesh",
  "maxAgents": 6,
  "strategy": "adaptive"
})

// Orchestrate optimization task
mcp__plugin_ruflo-core_ruflo__task_orchestrate({
  "task": "optimize performance",
  "strategy": "parallel",
  "priority": "high"
})
```

### Using CLI (Fallback)
`ruflo swarm "optimize performance" --strategy optimization`

## Agent Roles

### Agent Spawning with MCP
```javascript
// Spawn optimization agents
mcp__plugin_ruflo-core_ruflo__agent_spawn({
  "type": "optimizer",
  "name": "Performance Profiler",
  "capabilities": ["profiling", "bottleneck-detection"]
})

mcp__plugin_ruflo-core_ruflo__agent_spawn({
  "type": "analyst",
  "name": "Memory Analyzer",
  "capabilities": ["memory-analysis", "leak-detection"]
})

mcp__plugin_ruflo-core_ruflo__agent_spawn({
  "type": "optimizer",
  "name": "Code Optimizer",
  "capabilities": ["code-optimization", "refactoring"]
})

mcp__plugin_ruflo-core_ruflo__agent_spawn({
  "type": "tester",
  "name": "Benchmark Runner",
  "capabilities": ["benchmarking", "performance-testing"]
})
```

## Optimization Areas

### Performance Analysis
```javascript
// Analyze bottlenecks
mcp__plugin_ruflo-core_ruflo__bottleneck_analyze({
  "component": "all",
  "metrics": ["cpu", "memory", "io", "network"]
})

// Run benchmarks
mcp__plugin_ruflo-core_ruflo__benchmark_run({
  "suite": "performance"
})

// WASM optimization
mcp__plugin_ruflo-core_ruflo__wasm_optimize({
  "operation": "simd-acceleration"
})
```

### Optimization Operations
```javascript
// Optimize topology
mcp__plugin_ruflo-core_ruflo__topology_optimize({
  "swarmId": "optimization-swarm"
})

// DAA optimization
mcp__plugin_ruflo-core_ruflo__daa_optimization({
  "target": "performance",
  "metrics": ["speed", "memory", "efficiency"]
})

// Load balancing
mcp__plugin_ruflo-core_ruflo__load_balance({
  "swarmId": "optimization-swarm",
  "tasks": optimizationTasks
})
```

### Monitoring and Reporting
```javascript
// Performance report
mcp__plugin_ruflo-core_ruflo__performance_report({
  "format": "detailed",
  "timeframe": "7d"
})

// Trend analysis
mcp__plugin_ruflo-core_ruflo__trend_analysis({
  "metric": "performance",
  "period": "30d"
})

// Cost analysis
mcp__plugin_ruflo-core_ruflo__cost_analysis({
  "timeframe": "30d"
})
```
