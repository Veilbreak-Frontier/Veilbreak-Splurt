import { CheckboxInput, type FeatureToggle } from '../../base';

export const cum_dripping_pref: FeatureToggle = {
  name: 'Cum Dripping',
  category: 'ERP',
  description:
    'Allows internal fluid leakage and dripping when wearing loose or uncovered lower garments.',
  component: CheckboxInput,
};

export const interaction_subtle_sound: FeatureToggle = {
  name: 'Interaction Subtle Sound',
  category: 'SOUND',
  description:
    'Plays the glockenspiel notification sound for subtle emotes triggered through the Mob Interaction menu.',
  component: CheckboxInput,
};
