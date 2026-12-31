import library, {
  greet,
  type LibraryConfig,
} from "@your-org/my-library";

const config: LibraryConfig = { name: "Next.js" };
const summary: string = library.createLibrarySummary(config);
const greeting: string = greet("Next.js");

void summary;
void greeting;
