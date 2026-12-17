import type { FeatureChoiced } from '../../base';
import { FeatureDropdownInput } from '../../dropdowns';

export const multiple_arms: FeatureChoiced = {
  name: 'Extra arm pairs',
  description: 'How many additional sets of arms to spawn with.',
  component: FeatureDropdownInput,
};
