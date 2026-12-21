# LinkedIn Article Package (General Version) - Requirements Traceability with StrictDoc + Parasoft

A de-branded, project-neutral version of the traceability article: no customer
or project names, no repository specifics. Use it for general thought-leadership
posting. The images live in this folder.

Images (upload at the marked spots):

| File | Size | Use |
|---|---|---|
| `li_general_cover_1200x627.png` | 1200x627 | Article cover (hero) |
| `li_general_flow_1200x675.png` | 1200x675 | In-article: the four-step flow |
| `li_general_gap_1200x675.png` | 1200x675 | In-article: the coverage-gap story |

---

## Headline options (pick one)

1. **Requirements Traceability That Maintains Itself: StrictDoc + Parasoft, From Requirement to Verified Test**
2. **Stop Building Traceability Matrices by Hand**
3. **Open-Source Requirements, Enterprise-Grade Evidence: StrictDoc to Parasoft DTP in One Pipeline**

Option 1 is the most searchable; option 2 the most provocative; option 3 lands
the open-source angle hardest.

---

## The article (paste into LinkedIn article editor)

*(text in **[brackets]** marks where to insert the images)*

---

**[COVER IMAGE: li_general_cover_1200x627.png]**

### Requirements Traceability That Maintains Itself

Ask any safety-critical software team what eats their weeks before an audit and
you will rarely hear "coding." You will hear: *assembling the evidence.* Which
requirement is verified by which test? Where is that written down? Is the
spreadsheet from March still true?

DO-178C, ISO 26262, IEC 62304 - every one of them asks the same question in a
different accent: *show me that every requirement was verified, by a test that
ran, against the code that shipped.*

Most teams answer it manually, in documents that go stale the day after the
release. It does not have to be that way. Traceability can be a by-product of
the build instead of a document someone maintains.

### The flow

Three roles carry the entire chain:

- **Requirements management: StrictDoc.** We used [StrictDoc](https://strictdoc.readthedocs.io/en/stable/),
  the open-source requirements management tool (Apache 2.0). Requirements live
  as plain-text `.sdoc` files - human-readable, diff-able, and versioned in the
  same Git repository as the code they describe. StrictDoc gives you a built-in
  web editor, a traceability matrix view, and one-command exports to HTML and
  CSV. That CSV export is the handshake: the requirements list becomes
  machine-readable input for the analytics layer. No license server, no ALM
  procurement cycle - and if your organization later standardizes on Polarion,
  Jama or Jira, the ingestion path below does not change.
- **Unit testing with coverage.** Each test case declares which requirement it
  verifies with a single annotation - one line, for example `// @req REQ-003` -
  in Parasoft C/C++test. That line is the entire linking effort. When the suite
  runs, the associations travel with the results.
- **The analytics hub.** Parasoft DTP ingests both sides - the StrictDoc
  requirement list and the test results with coverage - and renders the
  traceability picture: per-requirement verification status, test success
  rates, findings, and the source files involved.

**[IMAGE: li_general_flow_1200x675.png - the four-step flow]**

### One line per link

This is the part people expect to be painful, and it isn't. Binding a test to a
requirement is a single comment line in the test source:

```c
/* CPPTEST_TEST_CASE_BEGIN test_time_to_closest_finite_for_zero_speed */
// @req REQ-003
void test_time_to_closest_finite_for_zero_speed(void)
{
    float t = threat_time_to_closest(500.0f, 0.0f);
    CPPTEST_ASSERT((t > 0.0f) && (t < 1000000.0f));
}
```

When the tests run with coverage, C/C++test emits the associations together
with the results, and the report is published straight into DTP. No export
scripts, no manual mapping tables, no "I'll update the matrix after the
release."

### The report an auditor actually reads

**[IMAGE: li_general_gap_1200x675.png - the gap, highlighted]**

The DTP Requirements Traceability report shows, per requirement: test success
rate, test count, findings, and the source and test files involved. Green rows
are verified. Red rows have failing tests - and because the associations point
both ways, each failure leads you straight to the requirement it threatens.

Then there is the row every auditor hunts for: a requirement with **zero tests,
marked N/A**. The system flags the gap itself. The workflow closes the loop
back where it started - in StrictDoc, the untested requirement is right there
in the `.sdoc` source, waiting for the ticket that assigns its missing test.
Nobody has to remember that a requirement was never verified; the report says
it out loud on every build. The gap is found by the pipeline, not by the
auditor.

### Why this belongs in the pipeline, not in a document

Traceability is usually treated as an SDLC artifact - produced once, at the
end, by hand. Moving it into the build changes its nature:

- **It stays true.** The matrix is regenerated from the code and tests that
  actually ran. It cannot drift from reality, because it *is* reality.
- **It is continuous.** Every CI run refreshes the evidence - alongside the
  other things a modern pipeline already produces: artifacts, SBOMs, static
  analysis results.
- **It is bidirectional.** From DTP you can go requirement -> tests -> findings
  -> source files, and back. Impact analysis ("what breaks if this requirement
  changes?") becomes a click, not an archaeology dig.
- **It keeps requirements where code lives.** Because StrictDoc requirements
  are plain text in Git, they get the same review, history and branching
  discipline as the source itself. Requirements reviews become pull requests.
- **It scales to your ALM.** StrictDoc is one option - the ingestion path into
  DTP does not care where the requirement text lives.

### The cultural shift is smaller than you think

Teams resist traceability because they picture the old way: documents, sign-offs,
and a full-time matrix janitor. The automated way costs one annotated line per
test and one ingestion step in the pipeline - and it pays back the first time an
auditor asks a question your dashboard already answers.

*Engineering Software Lab (ESL) - eswlab.com | sales@eswlab.com*

---

## How to use the video (general posting strategy)

The companion video is the **general, de-branded walkthrough (5:16)**: it opens
on the ESL / Parasoft / StrictDoc title card, explains why traceability matters
for DO-178C-style evidence, shows the StrictDoc requirements document, the
DTP ingestion setup, the `@req` annotation in Parasoft C/C++test, the terminal
test run with 97% line coverage, and the live DTP Requirements Traceability
dashboard - including the REQ-010 zero-tests reveal. The narration names no
customer or project.

1. **Native video post.** Upload the video natively to LinkedIn (not as a
   YouTube link) - native video reaches far more feeds.
2. **Article embed.** The article editor accepts video upload or a YouTube
   embed - embed the video at the end of the article body.
3. **Link placement.** Put any external links (YouTube, repository, the live
   StrictDoc docs) in the **first comment**, not the post body - links in the
   body suppress reach.
4. **Clip.** The DTP gap-reveal moment (~4:05-4:30 of the video) makes a strong
   25-second standalone clip; the StrictDoc section (~2:04-2:34) is the natural
   second clip for an open-source audience.
5. **Timing.** Tuesday-Thursday, 8-10 AM CET for an engineering audience. Tag
   **Parasoft**, and reply to every comment in the first hour.

### First comment (paste under the video post)

> The requirements side is StrictDoc - open source, plain-text requirements
> versioned in Git right next to the code. The verification side is Parasoft
> C/C++test with one `@req` line per test. DTP turns the two into live,
> audit-ready traceability. Happy to walk anyone through how the pieces fit -
> sales@eswlab.com.

---

## References

- StrictDoc documentation: https://strictdoc.readthedocs.io/en/stable/
- StrictDoc project site: https://strictdoc-project.github.io/about/
- Parasoft - Requirements Traceability solution page:
  https://www.parasoft.com/solutions/requirements-traceability/
- Standards context: DO-178C (avionics), ISO 26262 (automotive), IEC 62304
  (medical) - all require requirement-to-verification traceability evidence.

## Hashtags

#StrictDoc #OpenSource #Parasoft #RequirementsTraceability #DTP #DO178C
#ISO26262 #UnitTesting #CodeCoverage #EmbeddedSoftware #SafetyCritical
#ContinuousTesting #ALM #SDLC #ESWLab
