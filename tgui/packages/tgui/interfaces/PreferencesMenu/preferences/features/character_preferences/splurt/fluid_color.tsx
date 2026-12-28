import {
  CheckboxInput,
  type Feature,
  FeatureColorInput,
  type FeatureToggle,
} from '../../base';

export const custom_fluid_color: FeatureToggle = {
  name: 'Cum Color Enable',
  component: CheckboxInput,
};

export const fluid_color: Feature<string> = {
  name: 'Cum Color',
  component: FeatureColorInput,
};

export const custom_fluid_glow: FeatureToggle = {
  name: 'Cum Glow',
  component: CheckboxInput,
};
