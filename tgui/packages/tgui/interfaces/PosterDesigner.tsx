import { useState } from 'react';
import {
  Box,
  Button,
  Flex,
  Input,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import { classes } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type PosterEntry = {
  name: string;
  desc: string;
  category: string;
  sprite: string;
};

type Data = {
  posters: PosterEntry[];
};

const CATEGORIES = ['All', 'Official', 'Custom', 'Contraband', 'Syndicate'];

export const PosterDesigner = (props) => {
  const { act, data } = useBackend<Data>();
  const { posters = [] } = data;
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('All');

  const query = searchQuery.trim().toLowerCase();
  const filteredPosters = posters.filter((poster) => {
    if (
      selectedCategory !== 'All' &&
      poster.category !== selectedCategory
    ) {
      return false;
    }
    if (!query) {
      return true;
    }
    return (
      poster.name.toLowerCase().includes(query) ||
      poster.desc.toLowerCase().includes(query) ||
      poster.category.toLowerCase().includes(query)
    );
  });

  return (
    <Window width={760} height={620} theme="ntos">
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Section>
              <Stack vertical>
                <Stack.Item>
                  <Input
                    autoFocus
                    fluid
                    placeholder="Search posters by name, description, or category..."
                    value={searchQuery}
                    onInput={(e, value) => setSearchQuery(value)}
                  />
                </Stack.Item>
                <Stack.Item>
                  <Flex justify="space-between" align="center">
                    <Flex.Item>
                      <Tabs>
                        {CATEGORIES.map((category) => (
                          <Tabs.Tab
                            key={category}
                            selected={selectedCategory === category}
                            onClick={() => setSelectedCategory(category)}
                          >
                            {category}
                          </Tabs.Tab>
                        ))}
                      </Tabs>
                    </Flex.Item>
                    <Flex.Item>
                      <Box color="label" fontSize="12px">
                        {filteredPosters.length} designs
                      </Box>
                    </Flex.Item>
                  </Flex>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable title="Select a Poster Design">
              <Flex wrap="wrap" justify="space-around">
                {filteredPosters.map((poster) => (
                  <Flex.Item key={poster.name} m={0.5}>
                    <Button
                      tooltip={`${poster.name} (${poster.category}) — ${poster.desc}`}
                      tooltipPosition="top"
                      width="132px"
                      p={1}
                      onClick={() => act('select_poster', { name: poster.name })}
                    >
                      <Stack vertical align="center">
                        <Stack.Item>
                          <Box
                            className={classes([
                              'posters96x96',
                              poster.sprite,
                            ])}
                          />
                        </Stack.Item>
                        <Stack.Item>
                          <Box
                            width="116px"
                            textAlign="center"
                            fontSize="11px"
                            style={{
                              overflow: 'hidden',
                              textOverflow: 'ellipsis',
                              whiteSpace: 'nowrap',
                            }}
                          >
                            {poster.name}
                          </Box>
                        </Stack.Item>
                      </Stack>
                    </Button>
                  </Flex.Item>
                ))}
              </Flex>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
