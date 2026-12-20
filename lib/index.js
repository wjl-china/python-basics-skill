import { createRequire } from 'node:module';
import { dirname, join } from 'node:path';

export const name = 'python-basics-skill';
export const PACKAGE_NAME = 'python-basics-skill';

export function resolvePythonBasicsSkillRoot(profileBaseUrl) {
  if (!profileBaseUrl) {
    throw new Error('python-basics-skill: missing DSH profile baseUrl for package resolution');
  }
  let manifestPath;
  try {
    manifestPath = createRequire(profileBaseUrl).resolve(`${PACKAGE_NAME}/package.json`);
  } catch (error) {
    throw new Error(
      `python-basics-skill: cannot resolve ${PACKAGE_NAME}/package.json from the DSH profile`,
      { cause: error },
    );
  }
  return join(dirname(manifestPath), 'skills');
}
