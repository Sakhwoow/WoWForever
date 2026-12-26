/*
 * Forever (HC #263): line of sight against the terrain heightmap.
 *
 * Map::isInLineOfSight only knew VMAP models and dynamic game objects, so a hill made of plain terrain
 * never blocked a caster (a necromancer on a dune cast at a player standing behind it).
 * This header is a pure function over a height callback so it can be tested outside the core
 * (ServerTools/terrain_los_test.cpp).
 */

#ifndef TERRAIN_LINE_OF_SIGHT_H
#define TERRAIN_LINE_OF_SIGHT_H

#include <algorithm>
#include <cmath>

namespace TerrainLos
{
    constexpr float MinDistance2D   = 6.0f;     // closer than this the terrain cannot hide anybody
    constexpr float MaxDistance2D   = 120.0f;   // longer rays are not checked (cost, and nobody casts that far)
    constexpr float SampleStep      = 2.0f;     // yards between terrain samples
    constexpr int   MaxSamples      = 48;
    constexpr float EndpointMargin  = 0.2f;     // an endpoint below the ground (cave, WMO under a hill) switches the check off
    constexpr float BlockMargin     = 0.5f;     // the ground has to rise this much above the ray to block it

    // heightAt(x, y, outHeight) returns false when there is no usable terrain height at the point
    // (grid not loaded, hole, no .map file); such a sample never blocks.
    // Returns true when the ground rises above the straight ray between the two points.
    template <typename HeightFn>
    bool IsBlocked(float x1, float y1, float z1, float x2, float y2, float z2, HeightFn&& heightAt)
    {
        float const dx = x2 - x1;
        float const dy = y2 - y1;
        float const dist2D = std::sqrt(dx * dx + dy * dy);
        if (dist2D < MinDistance2D || dist2D > MaxDistance2D)
            return false;

        float h = 0.0f;
        // both ends have to stand above the ground; otherwise (inside a cave or a building under a hill)
        // the ground surface is not between them and the check would be a false block
        if (!heightAt(x1, y1, h) || z1 < h + EndpointMargin)
            return false;
        if (!heightAt(x2, y2, h) || z2 < h + EndpointMargin)
            return false;

        int const samples = std::clamp(int(std::ceil(dist2D / SampleStep)), 2, MaxSamples);
        for (int i = 1; i < samples; ++i)
        {
            float const t = float(i) / float(samples);
            float const x = x1 + dx * t;
            float const y = y1 + dy * t;
            float const z = z1 + (z2 - z1) * t;
            if (heightAt(x, y, h) && h > z + BlockMargin)
                return true;
        }
        return false;
    }
}

#endif
