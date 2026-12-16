# SPDX-License-Identifier: MIT
"""Run with Python 3.11+. Coordinates are (x, y) from the upper left."""
from heapq import heappop, heappush
import json

START, GOAL = (0, 3), (9, 3)
WALLS = {(4, y) for y in range(5)} | {(7, y) for y in range(2, 7)}


def distance(p):
    x, y = p
    return abs(GOAL[0] - x) + abs(GOAL[1] - y)


def neighbors(p, walls):
    x, y = p
    for u, v in ((x+1, y), (x, y-1), (x-1, y), (x, y+1)):
        if 0 <= u < 10 and 0 <= v < 7 and (u, v) not in walls:
            yield u, v


def solve(walls=WALLS, estimate=distance):
    if START in walls or GOAL in walls:
        raise ValueError("Keep both terminals open")
    h = estimate(START)
    queue = [(h, h, START)]
    cost, parent = {START: 0}, {}
    steps = []
    while queue:
        f, h, p = heappop(queue)
        if f != cost[p] + h:
            continue
        if p != GOAL:
            for q in neighbors(p, walls):
                g = cost[p] + 1
                if q not in cost or g < cost[q]:
                    cost[q], parent[q] = g, p
                    k = estimate(q)
                    heappush(queue, (g+k, k, q))
        pending = sorted({q for a, b, q in queue if a == cost[q] + b})
        steps.append(dict(cell=p, g=cost[p], h=h, frontier=pending))
        if p == GOAL:
            path = [p]
            while p != START:
                p = parent[p]
                path.append(p)
            return dict(walls=sorted(walls), steps=steps, path=path[::-1], cost=cost[GOAL])
    raise ValueError("No path")


if __name__ == "__main__":
    trace = solve()
    trace["uniform_visits"] = len(solve(estimate=lambda p: 0)["steps"])
    print(json.dumps(trace, separators=(",", ":")))
