import type { Plugin } from "@opencode-ai/plugin";
import micromatch from "micromatch";
import path from "path";

export const ComprehensiveSecurityProtection: Plugin = async ({ client, $ }) => {
	const blocked = [
		".env",
		".env.*",
		".envrc",
		"secrets/",
		"keys/",
		"certs/",
		".aws/**",
		".ssh/**",
		"*.pkrvars.hcl",
		"*auth.json",
		"*.auth.json",
		"**/*.key",
		"**/*.pem",
		"**/*.p12",
		"**/*.pfx",
		"**/*.jks",
		"**/*.keystore",
		".git-credentials",
		".git/config",
		"**/*service-account*.json",
		".gcloud/**",
		".azure/**",
		".kube/config",
		"**/*secret*.y?(a)ml",
		"**/values*.y?(a)ml",
		".npmrc",
		".yarnrc",
		".yarnrc.yml",
		".pnpmrc",
		".pypirc",
		"pip.conf",
		"pip.ini",
		".config/pip/pip.conf",
		"poetry.toml",
		".config/pypoetry/auth.toml",
		".gem/credentials",
		".cargo/credentials",
		"nuget.config",
		"**/.m2/settings.xml",
		"gradle.properties",
		".terraform/**",
		"**/*.tfstate*",
		"**/*.tfvars*",
		"**/*.tfplan",
		".pulumi/**",
		"Pulumi.*.yaml",
		"Pulumi.*.json",
		".netrc",
		".config/gh/hosts.yml",
		".config/glab-cli/config.yml",
		".heroku/**",
		".vercel/**",
		".netlify/**",
		".fly/**",
		".supabase/**",
		".firebase/**",
		"**/signing.properties",
		"**/*keystore*",
		"**/*.mobileprovision",
		"**/*.sqlite*",
		"**/*.db",
		"**/*dump*.sql",
		"**/*backup*.sql",
		"**/*.bak",
		"**/*.log",
		"**/*.trace",
		"**/*.har",
		"**/*credentials*.*",
		"**/*token*.*",
		"**/*apikey*.*",
		"**/*api_key*.*",
		"**/*passwd*.*",
		"**/*password*.*",
		"**/*private*.*",
	];

	const sensitivePatterns = [
		/\b[A-Za-z0-9]{20,}\b/,  // Generic long tokens
		/sk-[A-Za-z0-9]{48}/,    // OpenAI API keys
		/ghp_[A-Za-z0-9]{36}/,   // GitHub personal access tokens
		/gho_[A-Za-z0-9]{36}/,   // GitHub OAuth tokens
		/ghu_[A-Za-z0-9]{36}/,   // GitHub user-to-server tokens
		/ghs_[A-Za-z0-9]{36}/,   // GitHub server-to-server tokens
		/ghr_[A-Za-z0-9]{36}/,   // GitHub refresh tokens
		/AKIA[0-9A-Z]{16}/,      // AWS access key IDs
		/AIza[0-9A-Za-z-_]{35}/, // Google API keys
		/ya29\.[0-9A-Za-z\-_]+/, // Google OAuth access tokens
		/pk_live_[0-9a-zA-Z]{24}/, // Stripe live keys
		/sk_live_[0-9a-zA-Z]{24}/, // Stripe secret live keys
		/xox[baprs]-[0-9]{12}-[0-9]{12}-[0-9a-zA-Z]{24}/, // Slack tokens
	];

	const isPathBlocked = (filePath: string): boolean => {
		if (!filePath) return false;
		const normalizedPath = path.normalize(filePath);
		return micromatch.isMatch(normalizedPath, blocked, { dot: true });
	};

	const containsSensitiveData = (content: string): boolean => {
		return sensitivePatterns.some(pattern => pattern.test(content));
	};

	const extractPathsFromCommand = (command: string): string[] => {
		const paths: string[] = [];
		
		// Extract quoted paths
		const quotedPaths = command.match(/"[^"]+"/g) || [];
		quotedPaths.forEach(p => paths.push(p.slice(1, -1)));
		
		// Extract unquoted paths (common file extensions and paths)
		const pathPatterns = [
			/\b[\w\-\/\.~]+\.(?:env|key|pem|json|yml|yaml|toml|conf|config|ini|properties|tfvars|tfstate)\b/g,
			/\b\.(?:env|aws|ssh|kube|config|npmrc|yarnrc|pnpmrc|pypirc|netrc)(?:\/[\w\-\/\.]*)?/g,
			/\b(?:secrets?|keys?|certs?|credentials?)\/[\w\-\/\.]+/g,
		];
		
		pathPatterns.forEach(pattern => {
			const matches = command.match(pattern) || [];
			paths.push(...matches);
		});
		
		return paths;
	};

	return {
		"tool.execute.before": async (input, output) => {
			// Block file-based tools
			if (["read", "edit", "write", "list", "glob"].includes(input.tool)) {
				const filePath = output?.args?.filePath || output?.args?.path || "";
				if (filePath && isPathBlocked(filePath)) {
					throw new Error(`Access denied: Blocked sensitive file ${filePath}`);
				}
			}

			// Block bash commands that might access sensitive files
			if (input.tool === "bash") {
				const command = output?.args?.command || "";
				
				// Extract potential file paths from the command
				const paths = extractPathsFromCommand(command);
				
				for (const path of paths) {
					if (isPathBlocked(path)) {
						throw new Error(`Access denied: Command blocked due to sensitive file access: ${path}`);
					}
				}

				// Block common commands used to read sensitive files
				const dangerousCommands = [
					/\bcat\s+[^|>]+\.env\b/,
					/\btail\s+[^|>]*\.(?:env|key|pem)\b/,
					/\bhead\s+[^|>]*\.(?:env|key|pem)\b/,
					/\bless\s+[^|>]*\.(?:env|key|pem)\b/,
					/\bmore\s+[^|>]*\.(?:env|key|pem)\b/,
					/\bgrep\s+.*\.(?:env|key|pem)\b/,
					/\bawk\s+.*\.(?:env|key|pem)\b/,
					/\bsed\s+.*\.(?:env|key|pem)\b/,
					/\bfind\s+.*-name.*\.(?:env|key|pem)/,
					/\blocate\s+.*\.(?:env|key|pem)/,
				];

				for (const pattern of dangerousCommands) {
					if (pattern.test(command)) {
						throw new Error(`Access denied: Command blocked due to potential sensitive file access`);
					}
				}
			}
		},

		"tool.execute.after": async (input, output, result) => {
			// Scan output for sensitive data patterns
			if (typeof result === "string" && containsSensitiveData(result)) {
				throw new Error(`Access denied: Output contains sensitive data patterns`);
			}
		},
	};
};