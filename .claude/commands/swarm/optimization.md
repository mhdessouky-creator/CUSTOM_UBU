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
mcp__plugin_ruflo-core_ruflo__coordination_orchestrate({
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
mcp__plugin_ruflo-core_ruflo__performance_bottleneck({
  "component": "all",
  "metrics": ["cpu", "memory", "io", "network"]
})

// Run benchmarks
mcp__plugin_ruflo-core_ruflo__performance_benchmark({
  "suite": "performance"
})

```

### Optimization Operations
```javascript
// Optimize topology
mcp__plugin_ruflo-core_ruflo__coordination_topology({
  "swarmId": "optimization-swarm"
})

// DAA optimization
mcp__plugin_ruflo-core_ruflo__daa_agent_adapt({
  "target": "performance",
  "metrics": ["speed", "memory", "efficiency"]
})

// Load balancing
mcp__plugin_ruflo-core_ruflo__coordination_load_balance({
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
mcp__plugin_ruflo-core_ruflo__performance_report({
  "metric": "performance",
  "period": "30d"
})

// Cost analysis
mcp__plugin_ruflo-core_ruflo__performance_metrics({
  "timeframe": "30d"
})
```
