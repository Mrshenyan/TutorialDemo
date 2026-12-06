export interface GlStats {
  frames: number;
  width: number;
  height: number;
}

export interface GlGlobalStats {
  totalFrames: number;
}

export const setSpeed: (speed: number) => void;
export const setColor: (gray: number) => void;
export const getStats: () => GlStats;
export const getGlobalStats: () => GlGlobalStats;
