import {
  CheckboxInput,
  type Feature,
  FeatureColorInput,
  type FeatureToggle,
} from '../../base';

export const custom_fluid_color: FeatureToggle = {
  name: 'Custom Fluid Color Enable',
  component: CheckboxInput,
};

export const fluid_color: Feature<string> = {
  name: 'Custom Fluid Color',
  component: FeatureColorInput,
};
