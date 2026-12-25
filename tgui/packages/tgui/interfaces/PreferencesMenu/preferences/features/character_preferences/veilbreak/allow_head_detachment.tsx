import { CheckboxInput, type FeatureToggle } from '../../base';

export const allow_head_detachment: FeatureToggle = {
  name: 'Allow Head Detachment',
  description:
    'Allows other players to detach or reattach your head and unlatch your coupling collar.',
  component: CheckboxInput,
};
