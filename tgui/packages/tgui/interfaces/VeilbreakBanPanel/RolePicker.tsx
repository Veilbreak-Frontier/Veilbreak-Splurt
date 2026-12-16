import { useMemo, useState } from 'react';
import { Box, Button, Input, Section, Stack } from 'tgui-core/components';

import type { RoleCategory } from './types';

type Props = {
  categories: RoleCategory[];
  selectedRoles: string[];
  onChange: (nextRoles: string[]) => void;
  alreadyBannedRoles?: string[];
  originallyUnbannedRoles?: string[];
  maxHeight?: string;
};

export function RolePicker(props: Props) {
  const {
    categories,
    selectedRoles,
    onChange,
    alreadyBannedRoles = [],
    originallyUnbannedRoles = [],
    maxHeight,
  } = props;

  const [filter, setFilter] = useState('');

  const selectedSet = useMemo(() => new Set(selectedRoles), [selectedRoles]);
  const bannedSet = useMemo(
    () => new Set(alreadyBannedRoles),
    [alreadyBannedRoles],
  );
  const unbannedSet = useMemo(
    () => new Set(originallyUnbannedRoles),
    [originallyUnbannedRoles],
  );

  const normalizedFilter = filter.trim().toLowerCase();

  const toggleRole = (role: string) => {
    if (selectedSet.has(role)) {
      onChange(selectedRoles.filter((item) => item !== role));
    } else {
      onChange([...selectedRoles, role]);
    }
  };

  const toggleCategory = (roles: string[]) => {
    const allSelected =
      roles.length > 0 && roles.every((role) => selectedSet.has(role));
    if (allSelected) {
      const removeSet = new Set(roles);
      onChange(selectedRoles.filter((item) => !removeSet.has(item)));
    } else {
      const next = new Set(selectedRoles);
      for (const role of roles) {
        next.add(role);
      }
      onChange(Array.from(next));
    }
  };

  const filteredCategories = useMemo(() => {
    if (!normalizedFilter) {
      return categories;
    }
    return categories
      .map((category) => {
        const nameMatches = category.name
          .toLowerCase()
          .includes(normalizedFilter);
        const matchingRoles = nameMatches
          ? category.roles
          : category.roles.filter((role) =>
              role.toLowerCase().includes(normalizedFilter),
            );
        return {
          ...category,
          roles: matchingRoles,
        };
      })
      .filter((category) => category.roles.length > 0);
  }, [categories, normalizedFilter]);

  return (
    <Section
      title={`Role Selection (${selectedRoles.length} selected)`}
      buttons={
        <Stack align="center">
          <Stack.Item>
            <Input
              width="200px"
              placeholder="Filter roles or departments..."
              value={filter}
              onChange={setFilter}
            />
          </Stack.Item>
          {!!filter && (
            <Stack.Item>
              <Button icon="times" onClick={() => setFilter('')}>
                Clear Filter
              </Button>
            </Stack.Item>
          )}
          <Stack.Item>
            <Button
              icon="eraser"
              disabled={selectedRoles.length === 0}
              onClick={() => onChange([])}
            >
              Clear Selected ({selectedRoles.length})
            </Button>
          </Stack.Item>
        </Stack>
      }
    >
      <Box
        style={{
          maxHeight: maxHeight ?? 'none',
          overflowY: maxHeight ? 'auto' : 'visible',
        }}
      >
        <Stack vertical>
          {filteredCategories.length === 0 && (
            <Stack.Item>
              <Box color="label">No roles match "{filter}".</Box>
            </Stack.Item>
          )}
          {filteredCategories.map((category) => {
            const selectedInCategory = category.roles.filter((role) =>
              selectedSet.has(role),
            ).length;
            const allSelected =
              category.roles.length > 0 &&
              selectedInCategory === category.roles.length;

            return (
              <Stack.Item key={category.name}>
                <Box
                  p={0.75}
                  style={{
                    borderLeft: `4px solid ${category.color}`,
                    backgroundColor: 'rgba(255, 255, 255, 0.03)',
                    borderRadius: '3px',
                  }}
                >
                  <Stack align="center" mb={0.5}>
                    <Stack.Item>
                      <Button.Checkbox
                        checked={allSelected}
                        bold
                        style={{
                          borderLeft: `3px solid ${category.color}`,
                        }}
                        onClick={() => toggleCategory(category.roles)}
                      >
                        {category.name} ({selectedInCategory}/
                        {category.roles.length})
                      </Button.Checkbox>
                    </Stack.Item>
                    {selectedInCategory > 0 && !allSelected && (
                      <Stack.Item>
                        <Box fontSize="0.85em" color="average">
                          Partial
                        </Box>
                      </Stack.Item>
                    )}
                  </Stack>
                  <Box
                    style={{ display: 'flex', flexWrap: 'wrap', gap: '4px' }}
                  >
                    {category.roles.map((role) => {
                      const isSelected = selectedSet.has(role);
                      const isAlreadyBanned = bannedSet.has(role);
                      const wasUnbanned = unbannedSet.has(role);

                      let tooltipText: string | undefined;
                      if (isAlreadyBanned) {
                        tooltipText = 'Already actively banned for this key';
                      } else if (wasUnbanned) {
                        tooltipText =
                          'Previously unbanned in this ban event (selecting will re-activate)';
                      }

                      return (
                        <Button.Checkbox
                          key={`${category.name}:${role}`}
                          checked={isSelected}
                          color={
                            isAlreadyBanned && !isSelected
                              ? 'bad'
                              : wasUnbanned && !isSelected
                                ? 'good'
                                : undefined
                          }
                          tooltip={tooltipText}
                          onClick={() => toggleRole(role)}
                        >
                          {role}
                          {isAlreadyBanned ? ' *' : ''}
                        </Button.Checkbox>
                      );
                    })}
                  </Box>
                </Box>
              </Stack.Item>
            );
          })}
        </Stack>
      </Box>
    </Section>
  );
}
