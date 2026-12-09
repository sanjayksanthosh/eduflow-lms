import 'dotenv/config';
import { PrismaClient } from '@prisma/client';
import { normalizeVideoUrl } from '../src/utils/videoUrl';

const prisma = new PrismaClient();

/**
 * Course catalogue from `Course_Subject_Overview.docx` (EduFlow LMS).
 *
 * The Power BI course was expanded using `Power_BI_Course_Content_Overview.docx`
 * (36 syllabus units with matching Google Drive video links).
 *
 * Each entry below is one course. Every topic in `topics` becomes a section
 * (module) inside the course, and each section gets one lesson named after the
 * topic. Topics map 1:1 onto lessons; video URLs (Google Drive / YouTube / direct)
 * can be attached afterwards through the admin lesson editor or the
 * `POST /api/admin/lessons/:id/video` endpoint.
 *
 * The script is idempotent: courses are upserted by slug, sections by title
 * within the course, and lessons by title within the section. Re-running it
 * only creates what is missing.
 */

type CourseTopic = string | { title: string; videoUrl?: string };

type CourseSeed = {
  title: string;
  slug: string;
  code: string;
  color: string;
  description: string;
  topics: CourseTopic[];
};

const courses: CourseSeed[] = [
  {
    title: 'Power BI',
    slug: 'power-bi',
    code: 'EDF-PBI',
    color: '#C0392B',
    description:
      'Business intelligence fundamentals, data modelling, reporting and AI-assisted analytics with Power BI.',
    topics: [
      {
        title: '1. Introduction to BI concepts',
        videoUrl:
          'https://drive.google.com/file/d/1M2bJV8Lkp0B-PUXnQRAMxjkRIRd6YhB6/view?usp=sharing',
      },
      {
        title: '2. Data transformations using Power Query Editor',
        videoUrl:
          'https://drive.google.com/file/d/1l7iKNSK2gHtoU-IuX6SuV1wzjgikMoZI/view?usp=sharing',
      },
      {
        title: '3. General transformations',
        videoUrl:
          'https://drive.google.com/file/d/1PLVKI0BoYqLWzz_hRUCJ6fU63yI06qcY/view?usp=sharing',
      },
      {
        title: '4. Text Transformations',
        videoUrl:
          'https://drive.google.com/file/d/1cCAUvSI6bzf3aJri7eqqMOuvI8KIjQ_y/view?usp=sharing',
      },
      {
        title: '5. Number Transformations',
        videoUrl:
          'https://drive.google.com/file/d/1ngWxHYTkESEviKaSqxPVKhPCGPvklG2Q/view?usp=sharing',
      },
      {
        title: '6. Date & Time Transformations',
        videoUrl:
          'https://drive.google.com/file/d/1ODwtEDM9DDA-BQqUWgT3u3POYx2EoUcB/view?usp=drive_link',
      },
      {
        title: '7. Any Column transformations',
        videoUrl:
          'https://drive.google.com/file/d/1ZzEwquGfRxAr9bNwMLmlH66mHbH1cWiQ/view?usp=drive_link',
      },
      {
        title: '8. Table',
        videoUrl:
          'https://drive.google.com/file/d/1KlSz1p8Rq7sic-ZPG2viEDXM5UboZnJF/view?usp=drive_link',
      },
      {
        title: '9. Add Columns',
        videoUrl:
          'https://drive.google.com/file/d/1rTt2Q232_0yABN-EEys3StdMAbt4nm0B/view?usp=drive_link',
      },
      {
        title: '10. Data Profiling',
        videoUrl:
          'https://drive.google.com/file/d/1aU3LMTOU9nfu9ozkAn48VLhLdOFdfsTO/view?usp=drive_link',
      },
      {
        title: '11. Merge Queries',
        videoUrl:
          'https://drive.google.com/file/d/1pr63t8DbHe3W6yI3ENfQtIsI2oDLnGnQ/view?usp=sharing',
      },
      {
        title: '12. Creating a basic report',
        videoUrl:
          'https://drive.google.com/file/d/1drkxaODTi3cpFsVfBPiSOBzgkOVxzC23/view?usp=drive_link',
      },
      {
        title: '13. Sales dataset',
        videoUrl:
          'https://drive.google.com/file/d/1SkDvD3GyMRuuHv0w9877-EVFzcB-ovG2/view?usp=sharing',
      },
      {
        title: '14. Hierarchy',
        videoUrl:
          'https://drive.google.com/file/d/1GGs65gzY5oDV9e9qIyLv1fn3PBgrEdeU/view?usp=sharing',
      },
      {
        title: '15. Introduction to DAX Functions',
        videoUrl:
          'https://drive.google.com/file/d/1clbCT1J-drXrgN0QC03UO_v1c66VW8RD/view?usp=sharing',
      },
      {
        title: '16. Conditional Formatting',
        videoUrl:
          'https://drive.google.com/file/d/1d9Ec8OqnRehUoWQ4r3XrL4geglSOWtUg/view?usp=drive_link',
      },
      {
        title: '17. Grouping & Edit Interactions',
        videoUrl:
          'https://drive.google.com/file/d/1qlAIpXyn43CTOr4jeB6wtLqY4xpq9BJM/view?usp=drive_link',
      },
      {
        title: '18. Tooltip',
        videoUrl:
          'https://drive.google.com/file/d/1-je6-H8Iw_lACFaEvs16MRxmo-P0w2nH/view?usp=drive_link',
      },
      {
        title: '19. Drill through',
        videoUrl:
          'https://drive.google.com/file/d/1pV7YmLsXKMhhwl6YsrIP75HvzIlKUNO2/view?usp=drive_link',
      },
      {
        title: '20. DAX filter modifiers – ALL and ALLSELECTED',
        videoUrl:
          'https://drive.google.com/file/d/16NdngBPwQ9MWqYUVwzi5b4cUidJZaNXP/view?usp=drive_link',
      },
      {
        title: '21. Parameters',
        videoUrl:
          'https://drive.google.com/file/d/13loCpl8LFvSKueS2juGsEVcOI5v5oWII/view?usp=drive_link',
      },
      {
        title: '22. Filters',
        videoUrl:
          'https://drive.google.com/file/d/13aFdPqyygcH1ZoY1wYFK3eXXT2FcPKuJ/view?usp=drive_link',
      },
      {
        title: '23. Custom Visuals',
        videoUrl:
          'https://drive.google.com/file/d/1gJBnrON6H6HEQK76Vw8SVxgC8goRfVvx/view?usp=drive_link',
      },
      {
        title: '24. Bookmarks',
        videoUrl:
          'https://drive.google.com/file/d/1-86xbKi9tZ2Ct9RKhyyC0yzuxFc7s0aq/view?usp=drive_link',
      },
      {
        title: '25. Buttons',
        videoUrl:
          'https://drive.google.com/file/d/1jY0RGtCszD8Xq7qZrAR6uzManQ3YYiE9/view?usp=drive_link',
      },
      {
        title: '26. Calculated Columns',
        videoUrl:
          'https://drive.google.com/file/d/1NyFMn4Zr8pp-rs2r2hdQgmqQ9emRdARU/view?usp=drive_link',
      },
      {
        title: '27. Calculated Tables',
        videoUrl:
          'https://drive.google.com/file/d/1qpG8DgTl2BubqFUrpJ9QQVxK88XSmfZe/view?usp=drive_link',
      },
      {
        title: '28. Variables',
        videoUrl:
          'https://drive.google.com/file/d/13-tejF_v1f0neYwrM6Fzaq0OOzBB_6F6/view?usp=drive_link',
      },
      {
        title: '29. Connecting to database',
        videoUrl:
          'https://drive.google.com/file/d/1W_9X34XCXMtjUvf7zioJCIUF9Y2BhvUW/view?usp=drive_link',
      },
      {
        title: '30. AI in Power BI',
        videoUrl:
          'https://drive.google.com/file/d/10pJ0bl_N8_RRaZpXmQjoBcpTiD4eLRq3/view?usp=drive_link',
      },
      {
        title: '31. Analytics Pane',
        videoUrl:
          'https://drive.google.com/file/d/1HFrS2zfic4LF116U9W_RtjyERYViNtmK/view?usp=drive_link',
      },
      {
        title: '32. Securing Power BI reports',
        videoUrl:
          'https://drive.google.com/file/d/1iHc2wvD0N5gzkzGB8JpNjyh5JSgoMxzZ/view?usp=drive_link',
      },
      { title: '33. Publishing reports to Power BI Service' },
      {
        title: '34. Paginated Reports',
        videoUrl:
          'https://drive.google.com/file/d/1LX1-t4cuHHf9iXbz5q67wO4e1pgCB11H/view?usp=drive_link',
      },
      {
        title: '35. Adding Python Visuals in Power BI Report',
        videoUrl:
          'https://drive.google.com/file/d/1QAQzezDZOAKWgNZqT_itiNGylyANqZFW/view?usp=drive_link',
      },
      {
        title: '36. Web Scraping in Power BI',
        videoUrl:
          'https://drive.google.com/file/d/1baxeKFxwCCmCW1RGIbqap18-_EvEvEZO/view?usp=drive_link',
      },
    ],
  },
  {
    title: 'Microsoft Excel',
    slug: 'microsoft-excel',
    code: 'EDF-XLS',
    color: '#1D8348',
    description:
      'Spreadsheet fundamentals, modelling, analysis and interactive dashboards with Excel.',
    topics: [
      {
        title: '1. What is a spreadsheet',
        videoUrl:
          'https://drive.google.com/open?id=1pspLnaeg3tQ-KChW_GkBK0qjCNP48tEU&usp=drive_copy',
      },
      {
        title: '2. What is Excel',
        videoUrl:
          'https://drive.google.com/open?id=1vpVjE1jK5HGnwLVDfl9iMEjWBWtxMs_h&usp=drive_copy',
      },
      {
        title: '3. What is a template',
        videoUrl:
          'https://drive.google.com/open?id=1ozq5tJcvUhJHMyivuvHfOZa5Ji2EolTR&usp=drive_copy',
      },
      {
        title: '4. Understanding the layout of an Excel application',
        videoUrl:
          'https://drive.google.com/open?id=1yWPNIrloGaCRBjqw3yX7D7_D2IwKTsfO&usp=drive_copy',
      },
      {
        title: '5. Tabs, ribbons and groups',
        videoUrl:
          'https://drive.google.com/open?id=1NyupDLIr4yfBE7JS-4KAGAnsrV123NoB&usp=drive_copy',
      },
      {
        title: '6. Cells, ranges and workbooks',
        videoUrl:
          'https://drive.google.com/open?id=1K5Xlyr0tBQY6XiuGUf-Gbay8MnMuDJwY&usp=drive_copy',
      },
      {
        title: '7. Navigating the spreadsheet',
        videoUrl:
          'https://drive.google.com/open?id=1DizAFbLcqyPUsry5CCIpAasnILmPVgZA&usp=drive_copy',
      },
      {
        title: '8. Common Excel shortcut keys',
        videoUrl:
          'https://drive.google.com/open?id=16PF5Gg0SZfXVnoY9d-1k3Xu6sz7g23L1&usp=drive_copy',
      },
      {
        title: '9. Create spreadsheet title',
        videoUrl:
          'https://drive.google.com/open?id=1Zfx_fjmzBNVj_0sLCBhPeqlSS750wLmO&usp=drive_copy',
      },
      {
        title: '10. Data types in Excel',
        videoUrl:
          'https://drive.google.com/open?id=1ky8CUxeGU012W4KQP_GLkGltSvuLNVjU&usp=drive_copy',
      },
      {
        title: '11. Cell reference',
        videoUrl:
          'https://drive.google.com/open?id=1XFqyMatUNRAE4VAzEvOOF1z1GO_WIZmS&usp=drive_copy',
      },
      {
        title: '12. Understanding the order of operations',
        videoUrl:
          'https://drive.google.com/open?id=1iO3o0xPq9rT-NqGJgedeF3_btINKD8Rm&usp=drive_copy',
      },
      {
        title: '13. Structure of an Excel function',
        videoUrl:
          'https://drive.google.com/open?id=1uLliRDulrJ2Ju-kq91OJTzcDd1A1EtWi&usp=drive_copy',
      },
      {
        title: '14. SUM, MIN, MAX and AVERAGE functions',
        videoUrl:
          'https://drive.google.com/open?id=1XHYWXzE4L2QzpqloqsKWQf2hB2llXHZH&usp=drive_copy',
      },
      {
        title: '15. COUNT, COUNTA and COUNTBLANK functions',
        videoUrl:
          'https://drive.google.com/open?id=1hobLeKDvBhGG5oUlpw60VhhZV0q3Rf5N&usp=drive_copy',
      },
      {
        title: '16. AutoSum',
        videoUrl:
          'https://drive.google.com/open?id=1L7SMjHxIZzVpxn_xpxS9JdrnEJtthaO4&usp=drive_copy',
      },
      {
        title: '17. Nested functions and operators',
        videoUrl:
          'https://drive.google.com/open?id=1WAGIUfgHExVsuz1j33lXOl2_zaoYInyE&usp=drive_copy',
      },
      {
        title: '18. Moving and copying a worksheet',
        videoUrl:
          'https://drive.google.com/open?id=1dl-PUdiJtoYlbmKsYWxRuLkXUqpJdqIr&usp=drive_copy',
      },
      {
        title: '19. Inserting and deleting rows/columns',
        videoUrl:
          'https://drive.google.com/open?id=15MDoqAH-iQ_JEsK7q5uU8GLz0GIzJvUZ&usp=drive_copy',
      },
      {
        title: '20. Changing width/height of cells',
        videoUrl:
          'https://drive.google.com/open?id=1708bxG-U_9v78pLkTMLmLmWROJ4WBn-s&usp=drive_copy',
      },
      {
        title: '21. Hiding and unhiding rows/columns',
        videoUrl:
          'https://drive.google.com/open?id=1Y_zg4i2tNMidaZ-QePTWVHMqyDS88r4l&usp=drive_copy',
      },
      {
        title: '22. Renaming worksheet',
        videoUrl:
          'https://drive.google.com/open?id=1fKfQsPbj3mURnCQx0nI98Zk1P2R52uJI&usp=drive_copy',
      },
      {
        title: '23. Deleting worksheet',
        videoUrl:
          'https://drive.google.com/open?id=1c4KAHS4KHM1JJtregBoyq83oUtxbIGoU&usp=drive_copy',
      },
      {
        title: '24. Font formatting commands',
        videoUrl:
          'https://drive.google.com/open?id=1fs2jnnx04efS5nOU8ftA_3YkzvOzmsAf&usp=drive_copy',
      },
      {
        title: '25. Cell formatting',
        videoUrl:
          'https://drive.google.com/open?id=1n-BKULXIY0hRxg9H-KF_cWTpOaK_YT4S&usp=drive_copy',
      },
      {
        title: '26. Text alignment & layout',
        videoUrl:
          'https://drive.google.com/open?id=1WZdNsfFHoHWYXWtJWibsfyN6R26c7GnA&usp=drive_copy',
      },
      {
        title: '27. Additional formatting options',
        videoUrl:
          'https://drive.google.com/open?id=1P5zcNWWet8Sz-IySi-eifWZR_hXfcr99&usp=drive_copy',
      },
      {
        title: '28. Conditional formatting',
        videoUrl:
          'https://drive.google.com/open?id=1JPFfhhs1Ocdwwzlw9ggmpfmSR892S5vp&usp=drive_copy',
      },
      {
        title: '29. List structure',
        videoUrl:
          'https://drive.google.com/open?id=1BnPRPwOHTAHXElOAGls179Y07Zxhnf8m&usp=drive_copy',
      },
      {
        title: '30. Sort',
        videoUrl:
          'https://drive.google.com/open?id=14k9ej8W76tGQRcJHXy-KmYI_LKT2Egsn&usp=drive_copy',
      },
      {
        title: '31. Filter',
        videoUrl:
          'https://drive.google.com/open?id=1o37afvH0tRC0_mxsZrzd4jFIlByTFygI&usp=drive_copy',
      },
      {
        title: '32. Subtotals',
        videoUrl:
          'https://drive.google.com/open?id=13zZr0PVRbKAReJwETvraAoxrWg5Aw1AL&usp=drive_copy',
      },
      {
        title: '33. Format as table',
        videoUrl:
          'https://drive.google.com/open?id=1YOnxZyBUwsNDz1dMZN6s8kyX1g_7inGH&usp=drive_copy',
      },
      {
        title: '34. Linking worksheets',
        videoUrl:
          'https://drive.google.com/open?id=1IdmRZKSfB571acLJsrijHPf-aRCAYyu0&usp=drive_copy',
      },
      {
        title: '35. Data consolidation',
        videoUrl:
          'https://drive.google.com/open?id=1Jf73IwjUV7_qtisvUKSM0ROepmEcXqYl&usp=drive_copy',
      },
      {
        title: '36. Importing from text file',
        videoUrl:
          'https://drive.google.com/open?id=1A2rY5XAvazRDtlmetoTSYIBJP8hN0Md8&usp=drive_copy',
      },
      {
        title: '37. Exporting to text file',
        videoUrl:
          'https://drive.google.com/open?id=1Hk7Olut8E-1RaYHWGwOrU_nRZ861qgqR&usp=drive_copy',
      },
      {
        title: '38. Understanding pivot tables',
        videoUrl:
          'https://drive.google.com/open?id=1YMLRnayavMTL5qyg7IK28juatVPaYbOz&usp=drive_copy',
      },
      {
        title: '39. Creating and modifying pivot table',
        videoUrl:
          'https://drive.google.com/open?id=1I1GdNBgT5uua1m-PngsYu-kLxTHUFxv-&usp=drive_copy',
      },
      {
        title: '40. Grouping and ungrouping data',
        videoUrl:
          'https://drive.google.com/open?id=1hSb-jBR_4wDrpPKqC_1__O15OmNmXHrq&usp=drive_copy',
      },
      {
        title: '41. Filtering pivot table data',
        videoUrl:
          'https://drive.google.com/open?id=12Ju2Dj6zeGi_uTA1fEQzxQGHsigtzASS&usp=drive_copy',
      },
      {
        title: '42. Creating basic charts in Excel',
        videoUrl:
          'https://drive.google.com/open?id=1ikF8CFedCJR2NnIB_wt3R17Eh8tu1Y6o&usp=drive_copy',
      },
      {
        title: '43. Creating pivot charts in Excel',
        videoUrl:
          'https://drive.google.com/open?id=1o21Uk-wdSFP-ql8YJb4eZ8Y2tj_9zbnB&usp=drive_copy',
      },
      {
        title: '44. Working with Excel name ranges',
        videoUrl:
          'https://drive.google.com/open?id=1A5hNS0R2SkxAD7J_7MGkhRT1s8p7L4pj&usp=drive_copy',
      },
      {
        title: '45. IF, COUNTIF and SUMIF functions',
        videoUrl:
          'https://drive.google.com/open?id=10xmJdgi7SnOiS4bVjhzzKUrTmwJQ2FfW&usp=drive_copy',
      },
      {
        title: '46. Nested functions',
        videoUrl:
          'https://drive.google.com/open?id=1IKV1_oDMiz8PRdh8NujSh1TVNZne-rcM&usp=drive_copy',
      },
      {
        title: '47. Lookup functions: VLOOKUP and HLOOKUP',
        videoUrl:
          'https://drive.google.com/open?id=1QN3Ab6JdtGCnoJdifs6etzKsuMu4b1lo&usp=drive_copy',
      },
      {
        title: '48. XLOOKUP, INDEX and MATCH',
        videoUrl:
          'https://drive.google.com/open?id=1UAaAubo-u-D8vvTz7DvlvZo5_MGJYuox&usp=drive_copy',
      },
      {
        title: '49. Flash Fill',
        videoUrl:
          'https://drive.google.com/open?id=1qkN4JI5XjnNvt356QkyL2uMkFbCGWQ3B&usp=drive_copy',
      },
      {
        title: '50. AI.Ask',
        videoUrl:
          'https://drive.google.com/open?id=1Y4vNLg1RQKD6r0iP6apKiiBDa-mUYvvd&usp=drive_copy',
      },
    ],
  },
  {
    title: 'Python Programming',
    slug: 'python-programming',
    code: 'EDF-PY',
    color: '#2C6AAB',
    description:
      'Python fundamentals, programming paradigms, and data analysis with visualisation libraries.',
    topics: [
      'Python introduction, IDEs, installation and setup',
      'Variables, identifiers and data types',
      'Strings and collections: lists, tuples, dictionaries and sets',
      'Input/output, operators and control flow',
      'Conditional statements, loops and functions',
      'File handling, modules and packages',
      'Object-oriented and functional programming',
      'Regular expressions and exception handling',
      'Data analysis and visualisation using NumPy, Pandas, Matplotlib and Seaborn',
      'Introduction to Artificial Intelligence',
    ],
  },
  {
    title: 'Statistics',
    slug: 'statistics',
    code: 'EDF-STA',
    color: '#117A65',
    description:
      'Descriptive statistics, probability, distributions and regression analysis for data-driven decisions.',
    topics: [
      'Introduction, importance and types of statistics',
      'Types of data: categorical and numerical',
      'Data visualisation techniques',
      'Measures of central tendency: mean, median and mode',
      'Measures of dispersion: variance, standard deviation and coefficient of variation',
      'Probability and probability distributions',
      'Normal distribution and Central Limit Theorem',
      'Point estimates and confidence intervals',
      'Correlation and regression analysis',
      'Trendlines and scatter-plot interpretation',
    ],
  },
  {
    title: 'Data Science, Machine Learning & Deep Learning',
    slug: 'data-science-machine-learning-deep-learning',
    code: 'EDF-DSC',
    color: '#B7950B',
    description:
      'Machine learning algorithms, deep learning architectures and applied data science workflows.',
    topics: [
      'Introduction to machine learning, algorithms and models',
      'Feature engineering: encoding and scaling',
      'Classification: KNN, SVM, Naive Bayes, Decision Trees and Random Forest',
      'Regression: simple linear, polynomial and multiple linear regression',
      'Handling imbalanced datasets',
      'Clustering: K-Means',
      'Hyperparameter tuning: Grid Search and Random Search',
      'Natural Language Processing (NLP) and its applications',
      'Sentiment analysis',
      'Deep learning: ANN, CNN, RNN and LSTM',
    ],
  },
  {
    title: 'Generative AI & LLM Applications',
    slug: 'generative-ai-llm-applications',
    code: 'EDF-GEN',
    color: '#CA6F1E',
    description:
      'Generative AI techniques: LLMs, prompting, multimodal generation, RAG and adversarial generation.',
    topics: [
      'Introduction to Artificial Intelligence and types of AI',
      'Large Language Models (LLMs) and how they work',
      'Prompting and prompt engineering',
      'Gemini API and text-based / image-based chatbot creation',
      'Image generation with Stable Diffusion',
      'Retrieval-Augmented Generation (RAG) workflows',
      'Embeddings and vector databases (including ChromaDB)',
      'Building a basic RAG system',
      'Generative Adversarial Networks (GANs) and applications',
    ],
  },
  {
    title: 'AI Agents, LangChain & Transformers',
    slug: 'ai-agents-langchain-transformers',
    code: 'EDF-AGT',
    color: '#1F618D',
    description:
      'AI agent architectures, LangChain workflows, transformer internals and their applications.',
    topics: [
      'Introduction to AI agents and how they work',
      'Agent architecture and architecture layers',
      'Perception module design',
      'Reasoning engines and function-based tool use',
      'LangChain: core components and workflow',
      'LangGraph: architecture, workflow and comparison with LangChain',
      'Transformer architecture and components',
      'Attention mechanism: Query, Key, Value and Multi-Head Attention',
      'Transformer blocks',
      'Applications of Transformers and comparison with RNNs',
    ],
  },
];

export const seedCourses = async (client: PrismaClient = prisma) => {
  for (const course of courses) {
    const savedCourse = await client.course.upsert({
      where: { slug: course.slug },
      update: {
        title: course.title,
        code: course.code,
        description: course.description,
        color: course.color,
      },
      create: {
        title: course.title,
        slug: course.slug,
        code: course.code,
        description: course.description,
        color: course.color,
      },
    });

    for (let topicIndex = 0; topicIndex < course.topics.length; topicIndex += 1) {
      const topic = course.topics[topicIndex];
      const topicTitle = typeof topic === 'string' ? topic : topic.title;
      // Power BI units carry their syllabus number ("1. ..."); lessons stay clean.
      const lessonTitle = topicTitle.replace(/^\d+\.\s+/, '');
      const video = normalizeVideoUrl(typeof topic === 'string' ? undefined : topic.videoUrl);

      let moduleRecord = await client.module.findFirst({
        where: { courseId: savedCourse.id, title: topicTitle },
      });

      if (!moduleRecord) {
        moduleRecord = await client.module.create({
          data: {
            courseId: savedCourse.id,
            title: topicTitle,
            description: `Section ${topicIndex + 1} of ${course.title}.`,
            order: topicIndex + 1,
          },
        });
      }

      const existingLesson = await client.lesson.findFirst({
        where: { moduleId: moduleRecord.id, title: lessonTitle },
      });
      if (existingLesson) continue;

      await client.lesson.create({
        data: {
          moduleId: moduleRecord.id,
          title: lessonTitle,
          description: `${lessonTitle} — ${course.title}.`,
          videoUrl: video.url ?? undefined,
          videoProvider: video.provider,
          order: 1,
          isPublished: true,
        },
      });
    }

    console.log(`Seeded course: ${course.title} (${course.topics.length} sections)`);
  }
};

const main = async () => {
  console.log('Seeding EduFlow LMS courses from the subject overview...');
  await seedCourses();
};

// Only run automatically when this file is executed directly. When it is
// imported by prisma/seed.ts, that script calls seedCourses() with its own
// Prisma client instead.
if (require.main === module) {
  main()
    .catch((e) => {
      console.error(e);
      process.exit(1);
    })
    .finally(async () => {
      await prisma.$disconnect();
    });
}
