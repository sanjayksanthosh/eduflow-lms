import 'dotenv/config';
import type { PrismaClient } from '@prisma/client';
import { normalizeVideoUrl } from '../src/utils/videoUrl';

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
    title: 'Agentic AI',
    slug: 'agentic-ai',
    code: 'EDF-AI',
    color: '#7C3AED',
    description:
      'Agentic AI concepts, LangChain, LangGraph, and transformer foundations.',
    topics: [
      { title: '1. What is an AI Agent.mp4', videoUrl: 'https://drive.google.com/open?id=112TddhGLb3Nm713DVu0-tT1VlWTSc-Mz&usp=drive_copy' },
      { title: '1.1. How an AI Agent Works.mp4', videoUrl: 'https://drive.google.com/open?id=1vrktdnDgZ6NBbfOB7AvZe2n3Q3_eKmt5&usp=drive_copy' },
      { title: '2.Agent Architecture Layers.mp4', videoUrl: 'https://drive.google.com/open?id=17n-G2WUb_coiVidukIJ7LeGAixWPWGIq&usp=drive_copy' },
      { title: '3.Perception Module Design.mp4', videoUrl: 'https://drive.google.com/open?id=1drJ--MOov0mR03HVr0rzmrc6uNdMfh1F&usp=drive_copy' },
      { title: '4. Reasoning Engine Implementation with functions.mp4', videoUrl: 'https://drive.google.com/open?id=15PNJPbYpbXGjJio2Hqcgvz4VQyVmiCBh&usp=drive_copy' },
      { title: '5.What is LangChain.mp4', videoUrl: 'https://drive.google.com/open?id=1Ewiq9jMMVwpgcrG4OQI9wY-Bw90UIZ7h&usp=drive_copy' },
      { title: '5.1. Core Components.mp4', videoUrl: 'https://drive.google.com/open?id=1W8OxYe2zS6QbXffIpivK6DFKjKE5Rnys&usp=drive_copy' },
      { title: '5.2. LangChain Workflow.mp4', videoUrl: 'https://drive.google.com/open?id=1SSotu6ZkWCpvJ6obBSi41fmfeKXZ5puy&usp=drive_copy' },
      { title: '6. What is LangGraph.mp4', videoUrl: 'https://drive.google.com/open?id=1jqH58UJ09yRh1iaV5CM3oExYR8Kk3GFT&usp=drive_copy' },
      { title: '6.1 LangGraph Architecture.mp4', videoUrl: 'https://drive.google.com/open?id=18jG75QVoQuvdLaAP5BKAKJfGImsSYckL&usp=drive_copy' },
      { title: '6.2 LangGraph Workflow Example.mp4', videoUrl: 'https://drive.google.com/open?id=1Zci8BfJtb97BGvHqS-KOgMQSHz7LsXyJ&usp=drive_copy' },
      { title: '6.3 LangChain vs LangGraph.mp4', videoUrl: 'https://drive.google.com/open?id=1h8oUh3FM2dPt5ii6TPdjQD8wGtpbmwAB&usp=drive_copy' },
      { title: '7. Why Transformers.mp4', videoUrl: 'https://drive.google.com/open?id=1uG8Dw77SHlAtyzyt09LYDKkYpkmGKhRN&usp=drive_copy' },
      { title: '7.1. Transformer Architecture Overview.mp4', videoUrl: 'https://drive.google.com/open?id=1FFDrCsrhe7or9WUNTlh-7mUOZokEwnny&usp=drive_copy' },
      { title: '8. Transformer Components.mp4', videoUrl: 'https://drive.google.com/open?id=1j0ljVSWME2cPn0UiDF7PukW39uY7lXVX&usp=drive_copy' },
      { title: '9. Attention Mechanism.mp4', videoUrl: 'https://drive.google.com/open?id=1PoI8KFyEm7SbkrsB0EaXDhqgn3vJ_aVV&usp=drive_copy' },
      { title: '9.1. Query, Key and Value (QKV).mp4', videoUrl: 'https://drive.google.com/open?id=1pr7y8AETps6la4IDOTej6300nQTwrxrB&usp=drive_copy' },
      { title: '9.2. Multi-Head Attention.mp4', videoUrl: 'https://drive.google.com/open?id=1tmm20NuVk1hoS4UbBrnjAXlFEnSnH_R8&usp=drive_copy' },
      { title: '10. Transformer Blocks.mp4', videoUrl: 'https://drive.google.com/open?id=1uaKdK75cjHQODBZQx_h34CPgi0f77zeE&usp=drive_copy' },
      { title: '11. Advantages and Applications of Transformers.mp4', videoUrl: 'https://drive.google.com/open?id=104K8kfNQmF8U8qO2QE0OZ4rDJdx5OLM1&usp=drive_copy' },
      { title: '12. Transformer vs RNN.mp4', videoUrl: 'https://drive.google.com/open?id=1JZmQvxCXzpQxDa4tqPrfe0tMmAVRqrsV&usp=drive_copy' },
    ],
  },
  {
    title: 'Data Science',
    slug: 'data-science',
    code: 'EDF-DS',
    color: '#2563EB',
    description:
      'Machine learning fundamentals, model types, and practical workflows.',
    topics: [
      { title: '1. Introduction to Machine Learning.mp4', videoUrl: 'https://drive.google.com/open?id=1xsH9D7vjx33HNosKGGlmCklipvajWF2b&usp=drive_copy' },
      { title: '1.1 Algorithms and Models in Machine Learning.mp4', videoUrl: 'https://drive.google.com/open?id=1jrFq_Drkqq-R2UdaT7dQ_WcyjcC51A3Q&usp=drive_copy' },
      { title: '1.2 Feature Engineering.mp4', videoUrl: 'https://drive.google.com/open?id=1_3dZ-lJLaPLLeMhjoV7y5te6yCEHd9r-&usp=drive_copy' },
      { title: '1.2.1. Encoding.mp4', videoUrl: 'https://drive.google.com/open?id=1OoSpt0d2vlAezeuikmUz291Qrke7mb9c&usp=drive_copy' },
      { title: '1.2.2. Scaling.mp4', videoUrl: 'https://drive.google.com/open?id=1FiWm8FG2IHqsn_stpmiJjSsfqFaF2liA&usp=drive_copy' },
      { title: '2. Types of Machine Learning.mp4', videoUrl: 'https://drive.google.com/open?id=1pSe75pMh1HEw7lhHDS46oeeOHL9foZhs&usp=drive_copy' },
      { title: '2.Types of Machine Learning.mp4', videoUrl: 'https://drive.google.com/open?id=1TiksrrIg80kPr13peIF8P2ghtBuEpN55&usp=drive_copy' },
      { title: '2.Types of Machine Learning.mp4', videoUrl: 'https://drive.google.com/open?id=1tukiHp5zeOHaQLTek-RcVip_E9AXTOh-&usp=drive_copy' },
      { title: '2.1 Classification.mp4', videoUrl: 'https://drive.google.com/open?id=1UzO0iQBMlQ1f0H5CM1ti6NkUu1T4VqnI&usp=drive_copy' },
      { title: '2.1.1 KNN.mp4', videoUrl: 'https://drive.google.com/open?id=1_xjkeKhqd-6LXDaNTjwkltv-sXnoFZ3U&usp=drive_copy' },
      { title: '2.1.1.1 Implementation of KNN Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1t2nT5hz2VEJza0xG0dADuKCcBJPdKH70&usp=drive_copy' },
      { title: '2.1.1.1 Implementation of KNN Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1zazPKIb97xkqtyS_5e6C9sZO11Dlxhbd&usp=drive_copy' },
      { title: '2.1.1.2 Performance measure.mp4', videoUrl: 'https://drive.google.com/open?id=1ugiExmj543uCIaDnhpRCDcEqdb-3g22n&usp=drive_copy' },
      { title: '2.1.1.3 Streamlit.mp4', videoUrl: 'https://drive.google.com/open?id=1BhWtZQdAFJXrl8H858WX7xk-98F5DKSz&usp=drive_copy' },
      { title: '2.1.2 SVM.mp4', videoUrl: 'https://drive.google.com/open?id=1ZTezgncX1Y7qWsCNAL6vELqgLWX4SGtD&usp=drive_copy' },
      { title: '2.1.2.1 SVM Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1RaEXG2YnB3Qfemho4LRmCSqf8ibUmyYu&usp=drive_copy' },
      { title: '2.1.3.Naive Bayes.mp4', videoUrl: 'https://drive.google.com/open?id=1BZDRJJfJVYEHGUf-ZJuhng76XauchWCi&usp=drive_copy' },
      { title: '2.1.3.1 Probability.mp4', videoUrl: 'https://drive.google.com/open?id=1Ti6Pli2Ljkkm4ed_mW9MBXfU0GfI5seX&usp=drive_copy' },
      { title: '2.1.3.2 Conditional Probability.mp4', videoUrl: 'https://drive.google.com/open?id=1T4Pm2LcJcwPUY-PRA7tpW-MosrGavgi0&usp=drive_copy' },
      { title: '2.1.3.3 Bayes Theorem.mp4', videoUrl: 'https://drive.google.com/open?id=1r7lZYIXJF2_fsPs52giVnUxDUfVhoVik&usp=drive_copy' },
      { title: '2.1.3.4 Q&A of Naive Bayes.mp4', videoUrl: 'https://drive.google.com/open?id=18oN6XVOYwTq84SGGvKT0BMief3SWSS6Z&usp=drive_copy' },
      { title: '2.1.3.5 Naive Bayes Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1wlvHStouj1iBJYY2pa3xJBc6pFNMig10&usp=drive_copy' },
      { title: '2.1.4 Decision Tree.mp4', videoUrl: 'https://drive.google.com/open?id=1FhjKu60wI3BGpN_w5GkL6Z-40E3_lhIG&usp=drive_copy' },
      { title: '2.1.4.1 Examples of decision tree.mp4', videoUrl: 'https://drive.google.com/open?id=1uBJGHBamrew6BRKzRHb9oJVZ2xcP6YsJ&usp=drive_copy' },
      { title: '2.1.4.2 Implementation of DT.mp4', videoUrl: 'https://drive.google.com/open?id=1l7F0xRQzEHkqgEmqplyIU0B5y3ci6rlC&usp=drive_copy' },
      { title: '2.1.5 Random Forest.mp4', videoUrl: 'https://drive.google.com/open?id=1oJpmIC707rvYW-owBlc7jk0j6hfNeBBV&usp=drive_copy' },
      { title: '2.1.5.1 Implementation of Random Forest.mp4', videoUrl: 'https://drive.google.com/open?id=1P5v6DyJz-sTrHBXzzNFAN0bDepjGwpzs&usp=drive_copy' },
      { title: '2.2 Regression.mp4', videoUrl: 'https://drive.google.com/open?id=14IECNPpLb00BbTGChK9HVqLXmDI0DeCa&usp=drive_copy' },
      { title: '2.2.1 Simple Linear Regression.mp4', videoUrl: 'https://drive.google.com/open?id=1-3rVhcbM4mhj3Q29ilJD0CNecrMLPsk-&usp=drive_copy' },
      { title: '2.2.1.1 Simple linear regression Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1RXStzVMzaA-Tg4wcuOwZEW_qDhgoAD4v&usp=drive_copy' },
      { title: '2.2.1.2 Performance of SLR.mp4', videoUrl: 'https://drive.google.com/open?id=1OVBP5DK-LCsH-4KPFglS9U_XaHjVwSxt&usp=drive_copy' },
      { title: '2.2.2 Polynomial Regression.mp4', videoUrl: 'https://drive.google.com/open?id=1GpJLMysOcdoiaNQXX_LnAZtT6OOpVyXO&usp=drive_copy' },
      { title: '2.2.2.1 Polynomial Regression Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1668zNnwxEq12RhxlfVay3AyJm5F6yuOf&usp=drive_copy' },
      { title: '2.2.2.1 Polynomial Regression Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1vEe5T18HqgMaOo9OlWRgPpyyEOuhTjLw&usp=drive_copy' },
      { title: '2.2.3 Multiple Linear Regression.mp4', videoUrl: 'https://drive.google.com/open?id=136alDLGk6Mwib-ojdnCwx_sci5fOFveF&usp=drive_copy' },
      { title: '2.2.3 Multiple Linear Regression.mp4', videoUrl: 'https://drive.google.com/open?id=1Nsmei3fQTTdXfesFe-l0O8i-qQOWrECB&usp=drive_copy' },
      { title: '2.2.3.1Multiple Linear Regression Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1J6AQaoS8WDFSAofhQ-JyfcwYTjXoU6dc&usp=drive_copy' },
      { title: '2.2.3.1Multiple Linear Regression Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1QPRqNbO1ux15KzZKmxm6s5zMmxS-jy_l&usp=drive_copy' },
      { title: '2.3 Handling Imbalanced Datasets.mp4', videoUrl: 'https://drive.google.com/open?id=1L5Ve5K1esCoPR612vmEHFbHD00sIywAN&usp=drive_copy' },
      { title: '2.3 Handling Imbalanced Datasets.mp4', videoUrl: 'https://drive.google.com/open?id=1Qtrrhy4AjeEhhApCrnrQndb0Bn4IOlMc&usp=drive_copy' },
      { title: '2.3.1 Implementation of Imbalanced Dataset.mp4', videoUrl: 'https://drive.google.com/open?id=1nLUwPkGW1XRUmGq_M4W8CHg1ys8ao48r&usp=drive_copy' },
      { title: '2.3.1 Implementation of Imbalanced Dataset.mp4', videoUrl: 'https://drive.google.com/open?id=1ukZhEFauJ-F8TpxQiTd7grIVvURtFXMO&usp=drive_copy' },
      { title: '2.4 Clustering.mp4', videoUrl: 'https://drive.google.com/open?id=1AKaPfkF7rEWxLoIvBA4_zTbNu035ggaw&usp=drive_copy' },
      { title: '2.4 Clustering.mp4', videoUrl: 'https://drive.google.com/open?id=1vrBCd-_kuCuuLlaB-lcupB17DFtLrPSt&usp=drive_copy' },
      { title: '2.4.1 K-Means Clustering.mp4', videoUrl: 'https://drive.google.com/open?id=1BkHqVJkxfFxw9aebGyxoYEVXXIoyRBBj&usp=drive_copy' },
      { title: '2.4.1 K-Means Clustering.mp4', videoUrl: 'https://drive.google.com/open?id=1Jz9IdfVU-5AmNU1Im9WtG-4jbr6drOav&usp=drive_copy' },
      { title: '2.4.1.1 K-Means Clustering Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1M9ez3S9NlKXL5qqZXVf_vvmQy-W7Jy_F&usp=drive_copy' },
      { title: '2.4.1.1 K-Means Clustering Algorithm.mp4', videoUrl: 'https://drive.google.com/open?id=1rKDUOGc7TBOPOFtZuioG4NV6yRGKgRtb&usp=drive_copy' },
      { title: '2.5 Hyperparameter Tuning (Grid Search, Random Search).mp4', videoUrl: 'https://drive.google.com/open?id=1Pk32JPDtupy_OTUzhrb0V9saHrEUT5e7&usp=drive_copy' },
      { title: '2.5 Hyperparameter Tuning (Grid Search, Random Search).mp4', videoUrl: 'https://drive.google.com/open?id=1fEH3rQeAemBj6iRMTGjs1FvhbD_sfHqI&usp=drive_copy' },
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
      { title: '1.1 What is Spreadsheet.mp4', videoUrl: 'https://drive.google.com/open?id=1pspLnaeg3tQ-KChW_GkBK0qjCNP48tEU&usp=drive_copy' },
      { title: '1.2 What is Excel.mp4', videoUrl: 'https://drive.google.com/open?id=1vpVjE1jK5HGnwLVDfl9iMEjWBWtxMs_h&usp=drive_copy' },
      { title: '1.3 What is Template.mp4', videoUrl: 'https://drive.google.com/open?id=1ozq5tJcvUhJHMyivuvHfOZa5Ji2EolTR&usp=drive_copy' },
      { title: '1.3.1 Template Example.mp4', videoUrl: 'https://drive.google.com/open?id=1yWPNIrloGaCRBjqw3yX7D7_D2IwKTsfO&usp=drive_copy' },
      { title: '1.4 Understanding Layout Of An Excel Application.mp4', videoUrl: 'https://drive.google.com/open?id=1NyupDLIr4yfBE7JS-4KAGAnsrV123NoB&usp=drive_copy' },
      { title: '1.5 Excel Shortcuts Keys.mp4', videoUrl: 'https://drive.google.com/open?id=1K5Xlyr0tBQY6XiuGUf-Gbay8MnMuDJwY&usp=drive_copy' },
      { title: '2.1 Creating Spreadsheet Title.mp4', videoUrl: 'https://drive.google.com/open?id=1DizAFbLcqyPUsry5CCIpAasnILmPVgZA&usp=drive_copy' },
      { title: '2.2 Data types in Excel.mp4', videoUrl: 'https://drive.google.com/open?id=16PF5Gg0SZfXVnoY9d-1k3Xu6sz7g23L1&usp=drive_copy' },
      { title: '2.3.1 Creating a monthly budget table and doing calculations.mp4', videoUrl: 'https://drive.google.com/open?id=1Zfx_fjmzBNVj_0sLCBhPeqlSS750wLmO&usp=drive_copy' },
      { title: '2.3.2 Cell Reference.mp4', videoUrl: 'https://drive.google.com/open?id=1ky8CUxeGU012W4KQP_GLkGltSvuLNVjU&usp=drive_copy' },
      { title: '2.4 Understanding the order of operation.mp4', videoUrl: 'https://drive.google.com/open?id=1XFqyMatUNRAE4VAzEvOOF1z1GO_WIZmS&usp=drive_copy' },
      { title: '3.1 Structure of an Excel function.mp4', videoUrl: 'https://drive.google.com/open?id=1iO3o0xPq9rT-NqGJgedeF3_btINKD8Rm&usp=drive_copy' },
      { title: '3.2 Basic Excel Functions.mp4', videoUrl: 'https://drive.google.com/open?id=1uLliRDulrJ2Ju-kq91OJTzcDd1A1EtWi&usp=drive_copy' },
      { title: '3.3 AutoSum Command.mp4', videoUrl: 'https://drive.google.com/open?id=1XHYWXzE4L2QzpqloqsKWQf2hB2llXHZH&usp=drive_copy' },
      { title: '4.1 Moving and Copying a Worksheet.mp4', videoUrl: 'https://drive.google.com/open?id=1hobLeKDvBhGG5oUlpw60VhhZV0q3Rf5N&usp=drive_copy' },
      { title: '4.2 Inserting and deleting Rows or Columns.mp4', videoUrl: 'https://drive.google.com/open?id=1L7SMjHxIZzVpxn_xpxS9JdrnEJtthaO4&usp=drive_copy' },
      { title: '4.3 changing width and height of the rows and columns.mp4', videoUrl: 'https://drive.google.com/open?id=1WAGIUfgHExVsuz1j33lXOl2_zaoYInyE&usp=drive_copy' },
      { title: '4.4 Hiding and unhiding excel rows and columns.mp4', videoUrl: 'https://drive.google.com/open?id=1dl-PUdiJtoYlbmKsYWxRuLkXUqpJdqIr&usp=drive_copy' },
      { title: '4.5 Renaming a worksheet.mp4', videoUrl: 'https://drive.google.com/open?id=15MDoqAH-iQ_JEsK7q5uU8GLz0GIzJvUZ&usp=drive_copy' },
      { title: '4.6 deleting a worksheet.mp4', videoUrl: 'https://drive.google.com/open?id=1708bxG-U_9v78pLkTMLmLmWROJ4WBn-s&usp=drive_copy' },
      { title: '5.1 Font formatting Commands.mp4', videoUrl: 'https://drive.google.com/open?id=1Y_zg4i2tNMidaZ-QePTWVHMqyDS88r4l&usp=drive_copy' },
      { title: '5.2 Cell Formatting Commands.mp4', videoUrl: 'https://drive.google.com/open?id=1fKfQsPbj3mURnCQx0nI98Zk1P2R52uJI&usp=drive_copy' },
      { title: '5.3 Text Alignment & Layout.mp4', videoUrl: 'https://drive.google.com/open?id=1c4KAHS4KHM1JJtregBoyq83oUtxbIGoU&usp=drive_copy' },
      { title: '5.4 Additional Formatting Options.mp4', videoUrl: 'https://drive.google.com/open?id=1fs2jnnx04efS5nOU8ftA_3YkzvOzmsAf&usp=drive_copy' },
      { title: '5.5 Conditional Formatting.mp4', videoUrl: 'https://drive.google.com/open?id=1n-BKULXIY0hRxg9H-KF_cWTpOaK_YT4S&usp=drive_copy' },
      { title: '5.5.1 New Rule And Mangae Rule.mp4', videoUrl: 'https://drive.google.com/open?id=1WZdNsfFHoHWYXWtJWibsfyN6R26c7GnA&usp=drive_copy' },
      { title: '6.1 List Structure.mp4', videoUrl: 'https://drive.google.com/open?id=1P5zcNWWet8Sz-IySi-eifWZR_hXfcr99&usp=drive_copy' },
      { title: '6.2 Sort.mp4', videoUrl: 'https://drive.google.com/open?id=1JPFfhhs1Ocdwwzlw9ggmpfmSR892S5vp&usp=drive_copy' },
      { title: '6.3 Filter.mp4', videoUrl: 'https://drive.google.com/open?id=1BnPRPwOHTAHXElOAGls179Y07Zxhnf8m&usp=drive_copy' },
      { title: '6.4 Subtotal.mp4', videoUrl: 'https://drive.google.com/open?id=14k9ej8W76tGQRcJHXy-KmYI_LKT2Egsn&usp=drive_copy' },
      { title: '6.5 Format As Table.mp4', videoUrl: 'https://drive.google.com/open?id=1o37afvH0tRC0_mxsZrzd4jFIlByTFygI&usp=drive_copy' },
      { title: '7.1 Linking Worksheet.mp4', videoUrl: 'https://drive.google.com/open?id=13zZr0PVRbKAReJwETvraAoxrWg5Aw1AL&usp=drive_copy' },
      { title: '8.1 importing from text file.mp4', videoUrl: 'https://drive.google.com/open?id=1YOnxZyBUwsNDz1dMZN6s8kyX1g_7inGH&usp=drive_copy' },
      { title: '8.2 Exporting to text file.mp4', videoUrl: 'https://drive.google.com/open?id=1IdmRZKSfB571acLJsrijHPf-aRCAYyu0&usp=drive_copy' },
      { title: '9.1 Understanding Pivot Table.mp4', videoUrl: 'https://drive.google.com/open?id=1Jf73IwjUV7_qtisvUKSM0ROepmEcXqYl&usp=drive_copy' },
      { title: '9.2 Creating & Modifying Pivot Table.mp4', videoUrl: 'https://drive.google.com/open?id=1A2rY5XAvazRDtlmetoTSYIBJP8hN0Md8&usp=drive_copy' },
      { title: '9.3 Grouping & Ungrouping of Pivot Table Data.mp4', videoUrl: 'https://drive.google.com/open?id=1Hk7Olut8E-1RaYHWGwOrU_nRZ861qgqR&usp=drive_copy' },
      { title: '9.4 Filtering Pivot Table data.mp4', videoUrl: 'https://drive.google.com/open?id=1YMLRnayavMTL5qyg7IK28juatVPaYbOz&usp=drive_copy' },
      { title: '9.5 Creating Basic Charts in Excel.mp4', videoUrl: 'https://drive.google.com/open?id=1I1GdNBgT5uua1m-PngsYu-kLxTHUFxv-&usp=drive_copy' },
      { title: '9.6 Creating Pivot Charts In Excel.mp4', videoUrl: 'https://drive.google.com/open?id=1hSb-jBR_4wDrpPKqC_1__O15OmNmXHrq&usp=drive_copy' },
      { title: '10.1Working with excel Name Ranges.mp4', videoUrl: 'https://drive.google.com/open?id=12Ju2Dj6zeGi_uTA1fEQzxQGHsigtzASS&usp=drive_copy' },
      { title: '10.2 Conditional Functions.mp4', videoUrl: 'https://drive.google.com/open?id=1ikF8CFedCJR2NnIB_wt3R17Eh8tu1Y6o&usp=drive_copy' },
      { title: '10.3 Lookup functions.mp4', videoUrl: 'https://drive.google.com/open?id=1o21Uk-wdSFP-ql8YJb4eZ8Y2tj_9zbnB&usp=drive_copy' },
      { title: '11.1 Flash Fill.mp4', videoUrl: 'https://drive.google.com/open?id=1A5hNS0R2SkxAD7J_7MGkhRT1s8p7L4pj&usp=drive_copy' },
      { title: '11.2 AI.ASK.mp4', videoUrl: 'https://drive.google.com/open?id=10xmJdgi7SnOiS4bVjhzzKUrTmwJQ2FfW&usp=drive_copy' },
      { title: '11.3 AI.FILL.mp4', videoUrl: 'https://drive.google.com/open?id=1IKV1_oDMiz8PRdh8NujSh1TVNZne-rcM&usp=drive_copy' },
      { title: '11.4 AI.EXTRACT.mp4', videoUrl: 'https://drive.google.com/open?id=1QN3Ab6JdtGCnoJdifs6etzKsuMu4b1lo&usp=drive_copy' },
      { title: '11.5 AI.TRANSLATE.mp4', videoUrl: 'https://drive.google.com/open?id=1UAaAubo-u-D8vvTz7DvlvZo5_MGJYuox&usp=drive_copy' },
      { title: '11.6 AT.TABLE.mp4', videoUrl: 'https://drive.google.com/open?id=1qkN4JI5XjnNvt356QkyL2uMkFbCGWQ3B&usp=drive_copy' },
      { title: '12.1 creating a Dashboard.mp4', videoUrl: 'https://drive.google.com/open?id=1Y4vNLg1RQKD6r0iP6apKiiBDa-mUYvvd&usp=drive_copy' },
    ],
  },
  {
    title: 'Gen AI',
    slug: 'generative-ai',
    code: 'EDF-GENAI',
    color: '#9333EA',
    description:
      'Generative AI, LLMs, prompts, RAG, Stable Diffusion, and GANs.',
    topics: [
      { title: '1. What is AI.mp4', videoUrl: 'https://drive.google.com/open?id=1daRoGkoymBIjz4NCi9-v0A8s9m-HK_nY&usp=drive_copy' },
      { title: '1.1. Types of AI.MP4', videoUrl: 'https://drive.google.com/open?id=13t9Nr41jjIeKDNGt0lYqURnRB6UTXtoU&usp=drive_copy' },
      { title: '1.2. What are LLMs.mp4', videoUrl: 'https://drive.google.com/open?id=1BhfIaIDFm0_uVgz_TfKnAvKQ8RZPOatj&usp=drive_copy' },
      { title: '1.3. Working of LLM.mp4', videoUrl: 'https://drive.google.com/open?id=1Sd5wrPrv0bk96piygn5HhDk4YaLrLcDS&usp=drive_copy' },
      { title: '2.Gemini API Key genertaion.mp4', videoUrl: 'https://drive.google.com/open?id=1Mh6FZYtXZk0NAH6EDZRhFdRRx9us2stS&usp=drive_copy' },
      { title: '2.1. Text based chatterbot.mp4', videoUrl: 'https://drive.google.com/open?id=1B6DbxuXkV8E5y9q-jPtrN_Tz7WAHnVLl&usp=drive_copy' },
      { title: '2.2. Image based AI Chatbot.mp4', videoUrl: 'https://drive.google.com/open?id=1OBLaz6NxHMfVr2p8ZFROz9njH2cDaCAj&usp=drive_copy' },
      { title: '3.Stable Diffusion.mp4', videoUrl: 'https://drive.google.com/open?id=1tA_CDAXH_PabWLTBgXzypGwwzLh0_Ybe&usp=drive_copy' },
      { title: '3.1. Working of Stable Diffusion.mp4', videoUrl: 'https://drive.google.com/open?id=1l27ZqS3fSggYKQVu47l0j20n5c-yQQaS&usp=drive_copy' },
      { title: '3.1.1. Image Generation based on prompt.mp4', videoUrl: 'https://drive.google.com/open?id=1gmXKzpsmi6Wp_oyRKUSskdZgucPdjrAy&usp=drive_copy' },
      { title: '4.Chatbot Creation.MP4', videoUrl: 'https://drive.google.com/open?id=15B4m7rlH7WR6Hs-3Y6DsZwtulRVL8uwa&usp=drive_copy' },
      { title: '4.Chatbot Creation.MP4', videoUrl: 'https://drive.google.com/open?id=1rkiVJMJaxlMTamRd98sF2rTlfYIYxWhZ&usp=drive_copy' },
      { title: '5. Introduction to Prompt', videoUrl: 'https://drive.google.com/open?id=1ZRqC_w_GTLfsjVerfnqjvqDWKzuN9ADo&usp=drive_copy' },
      { title: '5. Introduction to Prompt', videoUrl: 'https://drive.google.com/open?id=1krruhRe1QEh1ZTU0PjREQrM_tZd5gxXl&usp=drive_copy' },
      { title: '5.1. Prompt Engineering', videoUrl: 'https://drive.google.com/open?id=10h85EwFhYlZHhQbzsSo9eP6kG4UdRtSw&usp=drive_copy' },
      { title: '5.1. Prompt Engineering', videoUrl: 'https://drive.google.com/open?id=1MTgj077MatKtsrAfEqdz_ALO4HY3e0Ee&usp=drive_copy' },
      { title: '6.RAG.mp4', videoUrl: 'https://drive.google.com/open?id=11PM8IeEdqEZjdxxFb1eo6jgbJwYn05QE&usp=drive_copy' },
      { title: '6.1. RAG Workflow.mp4', videoUrl: 'https://drive.google.com/open?id=1roonkibrYzy5Gr3VKd8dkuuo-Jw74zuK&usp=drive_copy' },
      { title: '6.1. RAG Workflow.mp4', videoUrl: 'https://drive.google.com/open?id=1zM7ZzfGwOr-toFekdV2J1TlH0LjrmZL0&usp=drive_copy' },
      { title: '6.1.1. Indexing/Preparation (Offline).mp4', videoUrl: 'https://drive.google.com/open?id=1E3YcjZcov-91W2IlFF_6soXtAnBBMkW8&usp=drive_copy' },
      { title: '6.1.1. Indexing/Preparation (Offline).mp4', videoUrl: 'https://drive.google.com/open?id=1RQBI-w12A7DP00DpFUYjreQolbQsf8g3&usp=drive_copy' },
      { title: '6.1.2. Retrieval & Generation(Runtime).mp4', videoUrl: 'https://drive.google.com/open?id=1GP_W7UrSVSV4TqcfgVB6-92gdsHDu9Ka&usp=drive_copy' },
      { title: '6.1.2. Retrieval & Generation(Runtime).mp4', videoUrl: 'https://drive.google.com/open?id=1nPmlZKE_SQtBDvWRkFpJf1Poc2BCVbDc&usp=drive_copy' },
      { title: '6.2. What are embeddings.mp4', videoUrl: 'https://drive.google.com/open?id=1CRqk5rg2hXu2ksL8uHcZN_dbleLop2i_&usp=drive_copy' },
      { title: '6.2. What are embeddings.mp4', videoUrl: 'https://drive.google.com/open?id=1omp2g_GP7kvEt8GIon0t6Eq1TvkjJNl4&usp=drive_copy' },
      { title: '6.2.1. Why we need embedding s.mp4', videoUrl: 'https://drive.google.com/open?id=1sLhhmiZXssdxP_edUVCt7pmKB72QSrgO&usp=drive_copy' },
      { title: '6.2.1. Why we need embedding s.mp4', videoUrl: 'https://drive.google.com/open?id=1u8XOzBLybch3mKgtysh3BJ1RckXNC181&usp=drive_copy' },
      { title: '6.2.2. Tools for embeddings.mp4', videoUrl: 'https://drive.google.com/open?id=1Gln3cp2Tq750jAETEUXfPuWcATewoIC8&usp=drive_copy' },
      { title: '6.2.2. Tools for embeddings.mp4', videoUrl: 'https://drive.google.com/open?id=1ftLeMJs4-9ERyqvNEqIKlS336WkSyNas&usp=drive_copy' },
      { title: '6.3. What is a Vector Database.mp4', videoUrl: 'https://drive.google.com/open?id=13ZaK9KWqU_sDRUfGzEnqzY6FMd53H3dw&usp=drive_copy' },
      { title: '6.3. What is a Vector Database.mp4', videoUrl: 'https://drive.google.com/open?id=1FgFvpuC6OAXUIbaNe8Im9JZtEZgO8Ae4&usp=drive_copy' },
      { title: '6.3.1. Chroma DB.mp4', videoUrl: 'https://drive.google.com/open?id=1Ox2RkE7jR6HW23b-CxIPFal_R3XwBvpO&usp=drive_copy' },
      { title: '6.4. Building a Simple RAG System (Hands-on).MP4', videoUrl: 'https://drive.google.com/open?id=1chY7ggMw0pCfOzpTdCB3il3EQzUc8Dn2&usp=drive_copy' },
      { title: '7. What is GAN(Generative Adversarial Network).mp4', videoUrl: 'https://drive.google.com/open?id=1eoMEAhnXxAi4l0yoS8n0rJwQAAjG3pNi&usp=drive_copy' },
      { title: '7.1. Architecture of GAN', videoUrl: 'https://drive.google.com/open?id=1cl4soKzBd75EXLlVpQseMOZOdoN83sh9&usp=drive_copy' },
      { title: '7.1.1.Generator.mp4', videoUrl: 'https://drive.google.com/open?id=17Sc4j8miZu8RLkGOs_JbGgmrJ3_OMn2k&usp=drive_copy' },
      { title: '7.1.2. Discriminator', videoUrl: 'https://drive.google.com/open?id=1mOB4V_qw9ObiXn2TKZ-vgfHZX0ZLn_35&usp=drive_copy' },
      { title: '7.2. Application of GAN', videoUrl: 'https://drive.google.com/open?id=1veiqteuLWn-P4cu80auP_izojugOAMXi&usp=drive_copy' },
      { title: '7.2.1. Image Generation', videoUrl: 'https://drive.google.com/open?id=1P63BHQ7ii_Pph-8qj3tFuhr093SRhfPo&usp=drive_copy' },
      { title: '7.2.2. Image -to-Image Translation', videoUrl: 'https://drive.google.com/open?id=1P1D1NPaeykh-cpIhNfo25JVSP6pZE8lC&usp=drive_copy' },
    ],
  },
  {
    title: 'Power BI',
    slug: 'power-bi',
    code: 'EDF-PBI',
    color: '#C0392B',
    description:
      'Business intelligence fundamentals, data modelling, reporting and AI-assisted analytics with Power BI.',
    topics: [
      { title: '1.1 Business Analytics and its relevance.mp4', videoUrl: 'https://drive.google.com/open?id=1yTK5bhcu_iEwlocAiBfZJJGw8mz5vkuT&usp=drive_copy' },
      { title: '1.1 Business Analytics and its relevance.mp4', videoUrl: 'https://drive.google.com/open?id=1KwwSOJMVmXo9z-4ks2qP9WeBqLgt8LCi&usp=drive_copy' },
      { title: '1.1.2 Data Analytics.mp4', videoUrl: 'https://drive.google.com/open?id=10L6wRfzk7cZklDT_dhgwwcGjoF_Ho1i0&usp=drive_copy' },
      { title: '1.1.2 Data Analytics.mp4', videoUrl: 'https://drive.google.com/open?id=1kWpqle4VkULTebV8GG3A6eb37w2Iic4U&usp=drive_copy' },
      { title: '1.2 Advantages and Applications.mp4', videoUrl: 'https://drive.google.com/open?id=1SmIXfM4xYxNQPN7V42mXuYLr9AY2Q3l5&usp=drive_copy' },
      { title: '1.2 Advantages and Applications.mp4', videoUrl: 'https://drive.google.com/open?id=1hjIHKvFTpx1F6NeNDDofLPwWLeaVo-8J&usp=drive_copy' },
      { title: '1.2.1 Advantages.mp4', videoUrl: 'https://drive.google.com/open?id=12ugcL1gjdP6lqgDv1iuA--759DBOuglX&usp=drive_copy' },
      { title: '1.2.1 Advantages.mp4', videoUrl: 'https://drive.google.com/open?id=17-0U6yimUq8XXjyJ19_budq5GG6X7rJP&usp=drive_copy' },
      { title: '1.2.2 Applications.mp4', videoUrl: 'https://drive.google.com/open?id=1UzKTdL88l_xWRFohw-dHyn8g9V_UTE0N&usp=drive_copy' },
      { title: '1.2.2 Applications.mp4', videoUrl: 'https://drive.google.com/open?id=1fxRrcJtvzPGmjTrS_GDCq6HIK30xqXBy&usp=drive_copy' },
      { title: '1.3 Phases in BI.mp4', videoUrl: 'https://drive.google.com/open?id=10qtVrPh-z9TCx8aaM3xK-e3wBvEqwEY1&usp=drive_copy' },
      { title: '1.3 Phases in BI.mp4', videoUrl: 'https://drive.google.com/open?id=1jtGwGVF-8yxhtRw30WxNswIY5YLLchHT&usp=drive_copy' },
      { title: '1.4 BI Tools.mp4', videoUrl: 'https://drive.google.com/open?id=1ZIxfDyQ3PwO6xvQx7YPCW2LubRqogFeU&usp=drive_copy' },
      { title: '1.4 BI Tools.mp4', videoUrl: 'https://drive.google.com/open?id=1uniMuu0VAzqZ6TsSBIC8n9PDQk-9FxlW&usp=drive_copy' },
      { title: '1.5 Data modelling.mp4', videoUrl: 'https://drive.google.com/open?id=1133un0eIBZG9gOMdQffTqIHRe6GQudSX&usp=drive_copy' },
      { title: '1.5 Data modelling.mp4', videoUrl: 'https://drive.google.com/open?id=1xbS7pvCLsYt9PeZXwXwVUsOO7HuO0KDl&usp=drive_copy' },
      { title: '1.5.1 Facts.mp4', videoUrl: 'https://drive.google.com/open?id=15x6JwZa4wXsYayxAOj692v5S-iQVp5eK&usp=drive_copy' },
      { title: '1.5.1 Facts.mp4', videoUrl: 'https://drive.google.com/open?id=1XvmPJNFMiPP5RsElnKZAOMIxMMEvok-D&usp=drive_copy' },
      { title: '1.5.1.1 Additive.mp4', videoUrl: 'https://drive.google.com/open?id=1Soism2Ao9LL6KRzzo1hHcsc7fm1_USUz&usp=drive_copy' },
      { title: '1.5.1.1 Additive.mp4', videoUrl: 'https://drive.google.com/open?id=1rkrIihXAug-rZW6ewv2My9G3eLgJlIOn&usp=drive_copy' },
      { title: '1.5.1.2 Semi-Additive.mp4', videoUrl: 'https://drive.google.com/open?id=1knNkFFDARYcgw7T2L3cUIH2UFYU6crAd&usp=drive_copy' },
      { title: '1.5.1.3 Non Additive.mp4', videoUrl: 'https://drive.google.com/open?id=1CoDfkE0gK3JlQVw36g8mU2Lfyym9jcp_&usp=drive_copy' },
      { title: '1.5.2 Dimensions.mp4', videoUrl: 'https://drive.google.com/open?id=1ZKXxveon9QN4aEmJLiRAKwTD8rQ1__Tq&usp=drive_copy' },
      { title: '1.6 Data Model.mp4', videoUrl: 'https://drive.google.com/open?id=1Po99LYOqCJYgB1A39P6M1S1YTNlRfIyY&usp=drive_copy' },
      { title: '1.6.1 Star Schema.mp4', videoUrl: 'https://drive.google.com/open?id=1JWm46GNPYwXwB9IsVbRXlEUjTq_uqFPI&usp=drive_copy' },
      { title: '1.6.2 Snowflake Schema.mp4', videoUrl: 'https://drive.google.com/open?id=1s-ymvDoSBdFjCYG1KRsXyFYxuaEVrZBs&usp=drive_copy' },
      { title: '1.7 Introduction to Power BI.mp4', videoUrl: 'https://drive.google.com/open?id=1OEQ1wxfKNKiL1UQEk_e6ZwLA-SoA1Jj-&usp=drive_copy' },
      { title: '1.8 Power BI Components.mp4', videoUrl: 'https://drive.google.com/open?id=1TnAtwLnRlmhbiVXX5POTF72uUV9TjA7s&usp=drive_copy' },
      { title: '1.9 Power BI - importance.mp4', videoUrl: 'https://drive.google.com/open?id=175Ev-LMfjdbQSmK5VSjfO1V-U_HViBbG&usp=drive_copy' },
      { title: '1.10 Power bi Architecture.mp4', videoUrl: 'https://drive.google.com/open?id=1pba0mkLysyOGDzsUC7RZuBfVdqKaokbM&usp=drive_copy' },
      { title: '1.11 Downloading and Installing Power BI.mp4', videoUrl: 'https://drive.google.com/open?id=1LGWfCu8fTxYyYUbhZ9CfTGKbOEAfPVOP&usp=drive_copy' },
      { title: '2.1 Power Query Editor.mp4', videoUrl: 'https://drive.google.com/open?id=1da_m5lcMdZsYN4ZDrBwKuAxKT47_qh6m&usp=drive_copy' },
      { title: '2.1.1 Interface.mp4', videoUrl: 'https://drive.google.com/open?id=1PN9Q4ETM9t0xy25DdMMenq1p33DaymBV&usp=drive_copy' },
      { title: '2.1.2 Data Extraction.mp4', videoUrl: 'https://drive.google.com/open?id=1FdMaXFUg2cxyDuDQwDUVMvDzRuCqDUr5&usp=drive_copy' },
      { title: '2.1.3 Language.mp4', videoUrl: 'https://drive.google.com/open?id=1rdYic9S-TaGvR7AfosjRDe6cjPUaVRHm&usp=drive_copy' },
      { title: '2.1.4 Types Of Transformations-Text,Number,Date.mp4', videoUrl: 'https://drive.google.com/open?id=1qdDhrhgFq2tHk8KRPqCp-2igVjSGOb95&usp=drive_copy' },
      { title: '3.1 Data Extraction.mp4', videoUrl: 'https://drive.google.com/open?id=1ahcEvSqMyBEa62KH0-DHuLHYGjD2e0La&usp=drive_copy' },
      { title: '3.1.1 New source.mp4', videoUrl: 'https://drive.google.com/open?id=1DPsm5A9lPpZr8XRk1crJdI-XUz91uRti&usp=drive_copy' },
      { title: '3.1.2 Recent sources.mp4', videoUrl: 'https://drive.google.com/open?id=1jirNCYuckBb7_wV0LU5wNOEHStOtL4iZ&usp=drive_copy' },
      { title: '3.2 Refresh data.mp4', videoUrl: 'https://drive.google.com/open?id=1V2wKgzaW7cCQ1OAxaG585mvXeZKbbkR9&usp=drive_copy' },
      { title: '3.2.1 Refresh Preview.mp4', videoUrl: 'https://drive.google.com/open?id=1Y6JKZDCQNiXRXDDZ3MscWvfntsKSYV3V&usp=drive_copy' },
      { title: '3.3 Managing Columns and Rows.mp4', videoUrl: 'https://drive.google.com/open?id=1zJHVwRaXHCcKWVFZSFInKm9vYEqRj82x&usp=drive_copy' },
      { title: '3.3.1 Choose columns.mp4', videoUrl: 'https://drive.google.com/open?id=155EgJYJHnEFGxFDJy3zy_Hn14K4rcFX-&usp=drive_copy' },
      { title: '3.3.1.1 Choose Columns.mp4', videoUrl: 'https://drive.google.com/open?id=1bClerp4NAE8g3eVVMAV09jr1IuMUeyAM&usp=drive_copy' },
      { title: '3.3.1.2 Go To Column.mp4', videoUrl: 'https://drive.google.com/open?id=1x9B9lJNa1WAhkF6U6l8mc57v8fdFkUor&usp=drive_copy' },
      { title: '3.3.2 Remove Columns.mp4', videoUrl: 'https://drive.google.com/open?id=1I7sdk7pEBPlTMb7HebwK5kd8m2_DlwFr&usp=drive_copy' },
      { title: '3.3.2.1 Remove Columns.mp4', videoUrl: 'https://drive.google.com/open?id=1JXvs8sxVDaGrcKu38PqhYsm30RyBieAo&usp=drive_copy' },
      { title: '3.3.2.2 Remove Other Columns.mp4', videoUrl: 'https://drive.google.com/open?id=1pGe2w3559z4DUm6WbUl1gO54uIHYBC8F&usp=drive_copy' },
      { title: '3.3.3.1 Keep Top Rows.mp4', videoUrl: 'https://drive.google.com/open?id=17VhMEQGEJpFjiLVXjsFOzctsRocq3-Sn&usp=drive_copy' },
      { title: '3.3.3.2 Keep Bottom Rows.mp4', videoUrl: 'https://drive.google.com/open?id=1-XuC1aRc9zpDzGKYoGp9eMlyLHCXrNd9&usp=drive_copy' },
    ],
  },
  {
    title: 'Python',
    slug: 'python-programming',
    code: 'EDF-PY',
    color: '#C47A15',
    description:
      'Python programming from foundations through practical data tasks.',
    topics: [
      { title: '1.1 What is a Programming Language.mp4', videoUrl: 'https://drive.google.com/open?id=1684Aj4cwZtAaS72HBurD6LJAdDj43rAD&usp=drive_copy' },
      { title: '1.2 integrated development program (IDE).mp4', videoUrl: 'https://drive.google.com/open?id=1q1BZsQ-m7BaVHicduVnc4Zoc9EhQqu_S&usp=drive_copy' },
      { title: '1.2.1 Popular IDE for Python.mp4', videoUrl: 'https://drive.google.com/open?id=1Yo6dqnbw1FF7c1e9OdUp4L2y2UiPH1Rj&usp=drive_copy' },
      { title: '1.3.1 Why Python_ Exploring its versatility and applications.mp4', videoUrl: 'https://drive.google.com/open?id=1Rw2IBOQxoY9GT4E0j39qo9Fu66Z5agUw&usp=drive_copy' },
      { title: '1.3.2 Advantages of Python for data analysis and visualization.mp4', videoUrl: 'https://drive.google.com/open?id=1sFBIjt4cFRfsygRbhirTq2-seEi-M2lW&usp=drive_copy' },
      { title: '1.3.3 Scope of Python in various industries.mp4', videoUrl: 'https://drive.google.com/open?id=19HQtAyouleUEd0nMxBLv6833fmYk63hn&usp=drive_copy' },
      { title: '1.4 Python Installation.mp4', videoUrl: 'https://drive.google.com/open?id=1L-VfMngcSsAEu3EWdANxYVud-Fcu24Ee&usp=drive_copy' },
      { title: '2.1 Identifiers.mp4', videoUrl: 'https://drive.google.com/open?id=1xvwWXBHUeD4W9zewJZNqJlUb2xz5patS&usp=drive_copy' },
      { title: '2.1.1 Rules In Identifiers.mp4', videoUrl: 'https://drive.google.com/open?id=1P2e2GSQke3FFRfMKDEpx6dPiy6adUTsW&usp=drive_copy' },
      { title: '2.2 Data Types.mp4', videoUrl: 'https://drive.google.com/open?id=10chXMEAPnIACnBIAV7Eexlt12ufUKNRl&usp=drive_copy' },
      { title: '2.2.1 Numeric data types.mp4', videoUrl: 'https://drive.google.com/open?id=1b8AtEAuRGV8gdFX8MJrI6PF-f5GMZMpR&usp=drive_copy' },
      { title: '2.2.2 Boolean data type.mp4', videoUrl: 'https://drive.google.com/open?id=15Tb7xZ1f5OKLH7IP_ms6l5JMtF0mTnys&usp=drive_copy' },
      { title: '2.2.3 String.mp4', videoUrl: 'https://drive.google.com/open?id=1dfjLQuW2awWM1CbOuBstwzH3_vvmzpMo&usp=drive_copy' },
      { title: '2.2.3.1 How to define a string.mp4', videoUrl: 'https://drive.google.com/open?id=1ffQ1tmTGA_xbtSOHZY_7nKa77x_Tc4so&usp=drive_copy' },
      { title: '2.2.3.2. String Operations.mp4', videoUrl: 'https://drive.google.com/open?id=1iOhwFSF186sZTTaZ60pHXljcHQcU1v4H&usp=drive_copy' },
      { title: '2.2.4. Collections.mp4', videoUrl: 'https://drive.google.com/open?id=1uf9R79txbWx9Lxk9Ujn7SE85fxyfCrL8&usp=drive_copy' },
      { title: '2.2.5. What is a list.mp4', videoUrl: 'https://drive.google.com/open?id=1FMDAJG2JF1lcg0OEUx-ODXAoG5n5iOca&usp=drive_copy' },
      { title: '2.2.5.1. How to define a list.mp4', videoUrl: 'https://drive.google.com/open?id=1LdV3KtFBvFchHdMX4DDo_yXkqX57T43D&usp=drive_copy' },
      { title: '2.2.5.2. List methods.mp4', videoUrl: 'https://drive.google.com/open?id=1vUNYTYHm_NOfDEvVPbke_-t5ll0IG7Uy&usp=drive_copy' },
      { title: '2.2.5.3. Common built in functions.mp4', videoUrl: 'https://drive.google.com/open?id=1avBDfpRZjA9QK6gDP9LV-2ur1yPUajTT&usp=drive_copy' },
      { title: '2.2.5.4. Nested list.mp4', videoUrl: 'https://drive.google.com/open?id=19UZVoFjd2rQt8T-9iDvTIp1ZTTiyiabh&usp=drive_copy' },
      { title: '2.2.6. What is a Tuple.mp4', videoUrl: 'https://drive.google.com/open?id=1cJt-9K6i1dv7jmqNHyJtwIos8VWmgv6c&usp=drive_copy' },
      { title: '2.2.6.1. Tuple methods.mp4', videoUrl: 'https://drive.google.com/open?id=1noWSlTvxvo1u_s1xRT6uAbGbm8PAdpEI&usp=drive_copy' },
      { title: '2.2.7. What is a Dictionary.mp4', videoUrl: 'https://drive.google.com/open?id=16LkIvc2_pTPi58vSDMiDqtcxhCZfxsYg&usp=drive_copy' },
      { title: '2.2.7.1. Dictionary Methods.mp4', videoUrl: 'https://drive.google.com/open?id=1zdH32eBMCH8SawhNlgtKVumwkimiaHXm&usp=drive_copy' },
      { title: '2.2.8. What is a Set.mp4', videoUrl: 'https://drive.google.com/open?id=14qX_7p6tcfbTKQKdvbeiqQPR4R1yOSbr&usp=drive_copy' },
      { title: '2.2.8.1. Set Operations.mp4', videoUrl: 'https://drive.google.com/open?id=1UeRDbsqJy07LavCIuiYEGHj6wTvlapMH&usp=drive_copy' },
      { title: '2.2.8.2. Set Methods.mp4', videoUrl: 'https://drive.google.com/open?id=1SgmKHSGqJkAGtAgOlb0k2X0JFG9n05uP&usp=drive_copy' },
      { title: '2.3. Input and Output Functions.mp4', videoUrl: 'https://drive.google.com/open?id=1lEiKDaBF7AcWyiTXFKynz_31n-aIxMOH&usp=drive_copy' },
      { title: '2.4. Operators.mp4', videoUrl: 'https://drive.google.com/open?id=1rsjqEN2mJrnorH6i7HRPq6CH84UPFk-g&usp=drive_copy' },
      { title: '2.5. Flow Controls.mp4', videoUrl: 'https://drive.google.com/open?id=144NMAVBe4b0WPSEvVRzyQ0VDLiHtzGjk&usp=drive_copy' },
      { title: '2.5. Flow Controls.mp4', videoUrl: 'https://drive.google.com/open?id=1gYIZKwpY4dFf81os2STZS-Z0TCIpE690&usp=drive_copy' },
      { title: '2.6. Conditional Statements.mp4', videoUrl: 'https://drive.google.com/open?id=1FA6e6vYDPiQhT4Ugq4OU5334SPZIcHwL&usp=drive_copy' },
      { title: '2.6. Conditional Statements.mp4', videoUrl: 'https://drive.google.com/open?id=1tgpdU3gGQDL4sWntMMc42gIHrg5HgLQQ&usp=drive_copy' },
      { title: '2.6.1. If statement.mp4', videoUrl: 'https://drive.google.com/open?id=1ccwa_Vs4HzVxe9-GBuQhOKu9ojH89Hc9&usp=drive_copy' },
      { title: '2.6.1. If statement.mp4', videoUrl: 'https://drive.google.com/open?id=1nCkLIuxpDrrvc54-8f4_QXb0UWfLhsuj&usp=drive_copy' },
      { title: '2.7. Looping Statements.mp4', videoUrl: 'https://drive.google.com/open?id=1Fw5sK25R_igcyq7X0QRBscm5NUN12Q9P&usp=drive_copy' },
      { title: '2.7. Looping Statements.mp4', videoUrl: 'https://drive.google.com/open?id=1cf2VXZKqZttrOm8TsTLN7x6XEQe6b187&usp=drive_copy' },
      { title: '2.7.1. For loop.mp4', videoUrl: 'https://drive.google.com/open?id=186PD5bB7XaFySClN7Z6aujH4uNocy-GU&usp=drive_copy' },
      { title: '2.7.1. For loop.mp4', videoUrl: 'https://drive.google.com/open?id=1m5geXkDnJaKybepeuZ43bbslhjHV9f1X&usp=drive_copy' },
      { title: '2.7.2. While loop.mp4', videoUrl: 'https://drive.google.com/open?id=1VofSr5q8IRMmxEFiaL2C4j9V6Tu4QfJT&usp=drive_copy' },
      { title: '2.7.2. While loop.mp4', videoUrl: 'https://drive.google.com/open?id=1uOqnBGSBcBAq9ildKiw2Lq0hDQc8S7KC&usp=drive_copy' },
      { title: '2.8. Jumping Statements.mp4', videoUrl: 'https://drive.google.com/open?id=1fGPsYD43lyKIx2cQiVsWrnoBWwyVjbin&usp=drive_copy' },
      { title: '2.8. Jumping Statements.mp4', videoUrl: 'https://drive.google.com/open?id=1xuj5WFLlHNnxA2Gqhl9yw280D90kZyXF&usp=drive_copy' },
      { title: '2.9. Functions.mp4', videoUrl: 'https://drive.google.com/open?id=1JqUW2B3OO_BQuEwQ3ttZmQzOhh2UI8ew&usp=drive_copy' },
      { title: '2.9. Functions.mp4', videoUrl: 'https://drive.google.com/open?id=1bS1f9GqLdpw7LyDpFdEEiaAM1d-p6G4w&usp=drive_copy' },
      { title: '2.10 File operations.mp4', videoUrl: 'https://drive.google.com/open?id=1Akf2NNDmAdQy78t5ihAeu2XIMxD3bX25&usp=drive_copy' },
      { title: '2.10 File operations.mp4', videoUrl: 'https://drive.google.com/open?id=1x_TOESLimW2VXo-PmA_YqCCoY2W60BMJ&usp=drive_copy' },
      { title: '2.11 Modules and Packages', videoUrl: 'https://drive.google.com/open?id=1NUIdRPSCLl3MSTv4P7o30eW2yzOKCGhK&usp=drive_copy' },
      { title: '2.11 Modules and Packages', videoUrl: 'https://drive.google.com/open?id=1rhjY6HeL0OvGaVlwoA-1y6xOrsayvelL&usp=drive_copy' },
    ],
  },
  {
    title: 'SQL',
    slug: 'sql',
    code: 'EDF-SQL',
    color: '#1F6F8B',
    description:
      'Relational database design and SQL querying for business data.',
    topics: [
      { title: '1.1 Data Vs Information.mp4', videoUrl: 'https://drive.google.com/open?id=1mRNr9jJUoJPwEEP2AxGIO7MOryXqmuDx&usp=drive_copy' },
      { title: '1.1.1 Definition of Data.mp4', videoUrl: 'https://drive.google.com/open?id=1uHCkpLeoVzVOI3R7f7QqYJZZriY_gByV&usp=drive_copy' },
      { title: '1.1.2 Definition of Information.mp4', videoUrl: 'https://drive.google.com/open?id=1ylUEhGvRh_1EujyGq5HR1tgGkoRmH7f7&usp=drive_copy' },
      { title: '1.2.1 What is a Database.mp4', videoUrl: 'https://drive.google.com/open?id=1PK671CqD59SQ3a_gbCC3Nf0KXKnrmPkH&usp=drive_copy' },
      { title: '1.2.2 Drawbacks of file system.mp4', videoUrl: 'https://drive.google.com/open?id=1w7tyeJkN5TD3CVeCOewR-Y5fGj6ydDAQ&usp=drive_copy' },
      { title: '1.2.3 Need for database.mp4', videoUrl: 'https://drive.google.com/open?id=1rpuB2GCASnuheZhnqYmAYU_FBxsSx3mA&usp=drive_copy' },
      { title: '1.3.1 DBMS.mp4', videoUrl: 'https://drive.google.com/open?id=1n_kSgEbbfKOUUdhQF1UwJlE8chXS5fG4&usp=drive_copy' },
      { title: '2.1 Oracle Versions.mp4', videoUrl: 'https://drive.google.com/open?id=18Ip7Vfp2SfFz6Ry1uUauBeRPl6Zfcx7m&usp=drive_copy' },
      { title: '2.2 installation of oracle xe.mp4', videoUrl: 'https://drive.google.com/open?id=1zodr4u8g5ImIu_ZiRbpitBh3afjMRymI&usp=drive_copy' },
      { title: '2.3 System User.mp4', videoUrl: 'https://drive.google.com/open?id=1yO_feXqG3uTe8VYgwLVWWK77w2GO0BQv&usp=drive_copy' },
      { title: '3. Accessing Oracle XE.mp4', videoUrl: 'https://drive.google.com/open?id=1cieYAErmQyfDBCuQ6mr3rH7k5NQUOPQL&usp=drive_copy' },
      { title: '4. Introduction to SQL.mp4', videoUrl: 'https://drive.google.com/open?id=1oKNbSTDc9wLqWTy6K5KWV4HLlcjAVD9W&usp=drive_copy' },
      { title: '5. User Management.mp4', videoUrl: 'https://drive.google.com/open?id=1IeXOK1Bw2Qr0yd5dtBvrblXIYihRtOIN&usp=drive_copy' },
      { title: '6. Oracle SQL Developer.mp4', videoUrl: 'https://drive.google.com/open?id=1oCBcnl8VM3ExvifXU_akZ5trOZcWV_kA&usp=drive_copy' },
      { title: '7. How Data is store in a Database.mp4', videoUrl: 'https://drive.google.com/open?id=11sOSAFko3CBBzm7cUWu9zqiX1mRT_khL&usp=drive_copy' },
      { title: '8. SQL Commands.mp4', videoUrl: 'https://drive.google.com/open?id=1whtwL--BBb7HZsjCTbICOaf03Ed-kIb2&usp=drive_copy' },
      { title: '9. DDL.mp4', videoUrl: 'https://drive.google.com/open?id=1vzHY4pkT2VKpi7WxTPfIQubJ5RfWq9ut&usp=drive_copy' },
      { title: '10. DML.mp4', videoUrl: 'https://drive.google.com/open?id=1NIa5NL7WO_umJZRSd3rPqYmKBsO8RaUd&usp=drive_copy' },
      { title: '11. DQL.mp4', videoUrl: 'https://drive.google.com/open?id=1sOpwRkkq_PQ1P0WWvhOFP-hysHSjhsp_&usp=drive_copy' },
      { title: '12. TCL.mp4', videoUrl: 'https://drive.google.com/open?id=1X1FyPrzn8LQ2F1jLXdqXJaBFqN4zRK3-&usp=drive_copy' },
      { title: '13. DCL.mp4', videoUrl: 'https://drive.google.com/open?id=1ezHFY1QvH5c7m_yVrpZekH1HSdGRoJ3e&usp=drive_copy' },
      { title: '14.1 Aggregate Functions.mp4', videoUrl: 'https://drive.google.com/open?id=1hPArtWlzDg686yTyS2fQ3C-rhciKoWxr&usp=drive_copy' },
      { title: '14.2 Group By Clause.mp4', videoUrl: 'https://drive.google.com/open?id=1Z6BcL4YWAy1FtBSGoFdgrOg_t44Shj8w&usp=drive_copy' },
      { title: '14.3 Having Clause.mp4', videoUrl: 'https://drive.google.com/open?id=1eguizHcKkbJsOuEpvigptqnUbN0Exxx8&usp=drive_copy' },
      { title: '15.1 JOINS.mp4', videoUrl: 'https://drive.google.com/open?id=1LPldOShvsT6LZGTAcbVV7iImt10W2BBa&usp=drive_copy' },
      { title: '15.2 Types of joins.mp4', videoUrl: 'https://drive.google.com/open?id=1ROn5eqKKXooftWq1HEJf8SjK1YtiFlmL&usp=drive_copy' },
      { title: '15.3 Joining Multiple Tables.mp4', videoUrl: 'https://drive.google.com/open?id=1UvroxnLqKKBZ0WsObxR6cv9A6N31w-58&usp=drive_copy' },
      { title: '16.1 String Funtions.mp4', videoUrl: 'https://drive.google.com/open?id=1UBRNVfTZAPlrPJPxbxk9kvku7xhBDrl3&usp=drive_copy' },
      { title: '16.2 Number Functions.mp4', videoUrl: 'https://drive.google.com/open?id=1jRiu4-nw0WX-nAN5j1ERYk5O1s3xD189&usp=drive_copy' },
      { title: '16.3 DateTime Functions.mp4', videoUrl: 'https://drive.google.com/open?id=1MipWzAaA4QUcdlwLx6A2uRXauSG_oWv8&usp=drive_copy' },
      { title: '17. SubQuery.mp4', videoUrl: 'https://drive.google.com/open?id=1qG0eRJnYPZwzCHqQqg8r0LBtUhijjqwP&usp=drive_copy' },
      { title: '18. Views.mp4', videoUrl: 'https://drive.google.com/open?id=1cFf6SdupprjM84Eso91d47avTPVOgTz-&usp=drive_copy' },
      { title: '19. Synonyms.mp4', videoUrl: 'https://drive.google.com/open?id=1JSKtELFeSA1Jv0V5-z0GnXHjjjye1ImB&usp=drive_copy' },
      { title: '20. index.mp4', videoUrl: 'https://drive.google.com/open?id=1tVUvYO1lu4IrpdH1NW1RhFn26DXm0XZc&usp=drive_copy' },
      { title: '21. Merge Query.mp4', videoUrl: 'https://drive.google.com/open?id=17M5fAFYeamFCv8kTGejCXzShr8iq80_i&usp=drive_copy' },
    ],
  },
  {
    title: 'Statistics',
    slug: 'statistics',
    code: 'EDF-STAT',
    color: '#0F766E',
    description:
      'Statistics for data analysis, inference and business decisions.',
    topics: [
      { title: '1. Introduction To Statistics.mp4', videoUrl: 'https://drive.google.com/open?id=134XfUa31ehUFv0fjGwAvBw-G0f17Wayl&usp=drive_copy' },
      { title: '2 Types OF Data.mp4', videoUrl: 'https://drive.google.com/open?id=1oKVuRtOEUelRONnsQ-ZKw4XTJqutI0cB&usp=drive_copy' },
      { title: '3. Data Visualization Techniques.mp4', videoUrl: 'https://drive.google.com/open?id=1r6-AaAE428SeRZZGz6bw2NLjetLXLcss&usp=drive_copy' },
      { title: '4. Descriptive Satistics.mp4', videoUrl: 'https://drive.google.com/open?id=1nd9zxG1IgWni8969SjyOFYZcD56yQ8pt&usp=drive_copy' },
      { title: '5. Measures Of Dispersion.mp4', videoUrl: 'https://drive.google.com/open?id=10dTFGf4EXMQxf8Z4oYoX0WWHg8IGCkzL&usp=drive_copy' },
      { title: '6.1 Probability Concepts,6.2 Probability Distributions.mp4', videoUrl: 'https://drive.google.com/open?id=12ovUzQDWxXBwIhNKpXDzsUsyqAaUOsYV&usp=drive_copy' },
      { title: '6.3 Normal Distribution.mp4', videoUrl: 'https://drive.google.com/open?id=17mMSi_lBPSnvl99GXwg5EmlCae8iZ9Kt&usp=drive_copy' },
      { title: '6.4 Central Limit theorm.mp4', videoUrl: 'https://drive.google.com/open?id=1KhBQQtQ4BJYSLaDqCuxtYEUKWujhx9wr&usp=drive_copy' },
      { title: '7 Estimates.mp4', videoUrl: 'https://drive.google.com/open?id=1_1j66nUIpV6MrD0ccfH8kUi7FxGOEOO3&usp=drive_copy' },
      { title: '8 Correraltion And Regression.mp4', videoUrl: 'https://drive.google.com/open?id=196hKLlKIz4DY49-v5K_ZwOLHwpo3GYEa&usp=drive_copy' },
    ],
  },
  {
    title: 'Tableau',
    slug: 'tableau',
    code: 'EDF-TBL',
    color: '#B7791F',
    description:
      'Tableau fundamentals, data connections and visual analytics.',
    topics: [
      { title: '1- Intro To Tableau.mp4', videoUrl: 'https://drive.google.com/open?id=1HVfrgfmfvE-KeQ2uGkVj9w-3AyIHMUuH&usp=drive_copy' },
      { title: '1.1. Features Of Tableau.mp4', videoUrl: 'https://drive.google.com/open?id=1OiR7NB9rxpxFznBbc7hsvtULsagwXPoj&usp=drive_copy' },
      { title: '1.2 Introduction to Tableau Products.mp4', videoUrl: 'https://drive.google.com/open?id=1RjL6mA7BrRl4Lmy8WmUL-Q7wS4MixCTo&usp=drive_copy' },
      { title: '1.2.1 Tableau Desktop.mp4', videoUrl: 'https://drive.google.com/open?id=1h9b7Qw4XAHK0w5RugS4FcLSZUczElAI0&usp=drive_copy' },
      { title: '1.2.2 Tableau Server.mp4', videoUrl: 'https://drive.google.com/open?id=1Mq8kyc0sw3XlUpWQTYc5eRUnNESYb__A&usp=drive_copy' },
      { title: '1.2.3 Tableau Online.mp4', videoUrl: 'https://drive.google.com/open?id=1pJtT1sLKM4OuON-7sOzRSqFa17jbDLAG&usp=drive_copy' },
      { title: '1.2.4 Tableau Reader.mp4', videoUrl: 'https://drive.google.com/open?id=1BnORX9Q-qt7-Xd0l_7yuZ4Yy4s_DqfVV&usp=drive_copy' },
      { title: '1.2.5 Tableau Public.mp4', videoUrl: 'https://drive.google.com/open?id=1DSUHbo-2ykoKjzcyryLQvlEDLcPLSNYj&usp=drive_copy' },
      { title: '1.3 Tableau Desktop Versions.mp4', videoUrl: 'https://drive.google.com/open?id=163OKf2sIQe4TlrusXG7CkJ6QA-0U-6mY&usp=drive_copy' },
      { title: '1.3.1 Installation.mp4', videoUrl: 'https://drive.google.com/open?id=1ndfARBekG0p3EjeDeNkpWiaUCyLdSA18&usp=drive_copy' },
      { title: '1.3.2 Interface Introduction.mp4', videoUrl: 'https://drive.google.com/open?id=1D0qpSPdD2uSmz5fuPgVgP-7eXiJMjT2O&usp=drive_copy' },
      { title: '1.3.3 Ways Of Saving Workbook.mp4', videoUrl: 'https://drive.google.com/open?id=1z_4ZZxpoQWR6BFCU_xGnKotby6PmtDPh&usp=drive_copy' },
      { title: '1.4 Connections In Tableau.mp4', videoUrl: 'https://drive.google.com/open?id=1iFfxeccpPR19GXp6LNtPg-iMgEYL0qC8&usp=drive_copy' },
      { title: '1.4.1 Live Connections.mp4', videoUrl: 'https://drive.google.com/open?id=1COpo02K6ok5mTN98G-AGa5oW6xCO6h6j&usp=drive_copy' },
      { title: '1.4.2 Extract Connections.mp4', videoUrl: 'https://drive.google.com/open?id=1CvBHXp383GuLXnh5GQR6fDxrfEi9x5f1&usp=drive_copy' },
      { title: '1.5 Tableau Public.mp4', videoUrl: 'https://drive.google.com/open?id=1v6-NXmE9IeI3XruSFy4hJ_R8UYwYYSSI&usp=drive_copy' },
      { title: '1.5.1 Tableau Public Installation.mp4', videoUrl: 'https://drive.google.com/open?id=1GKLtVqZmxajF0DrY7IgHRFN5nML3FFST&usp=drive_copy' },
      { title: '1.5.2 Comprision between Tableau Desktop and Tableau Public.mp4', videoUrl: 'https://drive.google.com/open?id=1_Lhn4uP1fuqHKgNKYImem5CE9rAYIJkH&usp=drive_copy' },
      { title: '2.1 Connectivity In Tableau.mp4', videoUrl: 'https://drive.google.com/open?id=1bLul14mcW55pZBigkyaKGcJl-hbwVP3t&usp=drive_copy' },
      { title: '2.1.1 Multiple Connections In Tableau.mp4', videoUrl: 'https://drive.google.com/open?id=1pPgAAHuVbqHpbvNb_ldPkGIaYLOFZ7Mq&usp=drive_copy' },
      { title: '2.1.2 Connecting to Oracle.mp4', videoUrl: 'https://drive.google.com/open?id=1xoxi4v706E6R-VTiUPqFQ7kR7gquJltm&usp=drive_copy' },
      { title: '2.2 Desktop Only Filters.mp4', videoUrl: 'https://drive.google.com/open?id=1wzVYKCkkH_mjYBj19lFeT2QYvCgK6llS&usp=drive_copy' },
      { title: '2.2.1 Data Source Filters.mp4', videoUrl: 'https://drive.google.com/open?id=19Vfn8lNm0hK47nFrdQe_yr8EYh6sL_L-&usp=drive_copy' },
      { title: '2.2.2 Extract Filters.mp4', videoUrl: 'https://drive.google.com/open?id=1OVnNvmXWwb1ySgnyfrePrtiuSNXT40_d&usp=drive_copy' },
      { title: '3 Tableau Public Data Handling.mp4', videoUrl: 'https://drive.google.com/open?id=1iAYR1EMod77uoP4CXGnQbEMsXSl7mXi8&usp=drive_copy' },
      { title: '3.1 Data Source Page.mp4', videoUrl: 'https://drive.google.com/open?id=111CpVdatZA5NY8L9fL5IYB7jkmo2s82R&usp=drive_copy' },
      { title: '3.1.1 Canvas.mp4', videoUrl: 'https://drive.google.com/open?id=1vBvGlAHws6NW1Scxqj9tm231OApBQ0aY&usp=drive_copy' },
      { title: '3.1.2 Relationships(Logical Layer).mp4', videoUrl: 'https://drive.google.com/open?id=149ZYx84QmdYu6SjTdANdOonl7ApfaDNl&usp=drive_copy' },
      { title: '3.1.3 Joins.mp4', videoUrl: 'https://drive.google.com/open?id=16YJHl7_yrlvOXYkl_5V_A7uVU9kxVcTf&usp=drive_copy' },
      { title: '3.1.4 Data Grid.mp4', videoUrl: 'https://drive.google.com/open?id=10yfOlFeCUk2YJd9psfyytxgbQG0Ps-LZ&usp=drive_copy' },
      { title: '3.1.5 Meta Data Grid.mp4', videoUrl: 'https://drive.google.com/open?id=1zecIJTj2nwKhnRhD50uljJftHiQRTLrh&usp=drive_copy' },
      { title: '3.1.6 Hiding and Unhiding.mp4', videoUrl: 'https://drive.google.com/open?id=140E51mUcHgMRZ0h-6sqKMgUL3Mvb4nva&usp=drive_copy' },
      { title: '3.1.7 Aliases.mp4', videoUrl: 'https://drive.google.com/open?id=1W2a4HtKAYD-5KoBc-ZR7HohOHsWDIMQb&usp=drive_copy' },
      { title: '3.1.8 Sorting.mp4', videoUrl: 'https://drive.google.com/open?id=1ZizLQmA8nHBcXkzvAB47QvirdZjy1KsR&usp=drive_copy' },
      { title: '3.2 Data Types.mp4', videoUrl: 'https://drive.google.com/open?id=1azIJM7_mhdRK_gUjuTW2-xnfeWZZxQUj&usp=drive_copy' },
      { title: '3.2.1 String.mp4', videoUrl: 'https://drive.google.com/open?id=1fDoDCHrd0UBrOitVAgZlS0Eu8iswg6xY&usp=drive_copy' },
      { title: '3.2.2 Number.mp4', videoUrl: 'https://drive.google.com/open?id=19kV_fbLou3NVpfx4Nqspx5nEH1Xodf6j&usp=drive_copy' },
      { title: '3.2.3 Date.mp4', videoUrl: 'https://drive.google.com/open?id=1YyCGvi9mkhsr3hXm5ioKD6vaQh3IlcF_&usp=drive_copy' },
      { title: '3.2.4 Geographical.mp4', videoUrl: 'https://drive.google.com/open?id=1NLibL5AniloSJWu12fMCz9YwkSporrXi&usp=drive_copy' },
      { title: '3.2.5 Boolean.mp4', videoUrl: 'https://drive.google.com/open?id=1WDSIXez8sevPhLfVLlJ0E7iIT6ViMB3G&usp=drive_copy' },
      { title: '3.3 Data Classification.mp4', videoUrl: 'https://drive.google.com/open?id=12bwuojnFbdqoZfOxowdhXT9vnMtx101O&usp=drive_copy' },
      { title: '3.4 Data Interpreter.mp4', videoUrl: 'https://drive.google.com/open?id=18LZmtgd76H1zkJsG_FWau9SRzYh8w1AX&usp=drive_copy' },
      { title: '4.1 Basic Visualization.mp4', videoUrl: 'https://drive.google.com/open?id=1_hQfx3MQuFK4qbTkpk7Y2nRnnhYew0Ut&usp=drive_copy' },
      { title: '4.1.1 Creating charts Using Dimensions & Measures.mp4', videoUrl: 'https://drive.google.com/open?id=1MqJ9B6FAdWACOyFBTvpAthy3bsqFXxwS&usp=drive_copy' },
      { title: '4.1.2 Formatting.mp4', videoUrl: 'https://drive.google.com/open?id=1MVaWOudnaRzCSOMZvDdrv7wJlPkkvsqF&usp=drive_copy' },
      { title: '4.1.3 Swapping And Sorting.mp4', videoUrl: 'https://drive.google.com/open?id=1PHofCBqZqKfRMTb7VMBsOoXqECy2QlGN&usp=drive_copy' },
      { title: '4.2 Basic Charts.mp4', videoUrl: 'https://drive.google.com/open?id=1VWUYAXjAjKjGNwtdx3jXEhAajDHO5aD2&usp=drive_copy' },
      { title: '4.3 Intermediate Charts.mp4', videoUrl: 'https://drive.google.com/open?id=1Cr4Pb3TP1qOvxbNwCs7A8wt4i8AMgRrG&usp=drive_copy' },
      { title: '4.4 Advanced Charts.mp4', videoUrl: 'https://drive.google.com/open?id=1Gfba4kH8EVdvL3_VURpMT5l-aJwhyEk2&usp=drive_copy' },
      { title: '5.1 Filters and parametres.mp4', videoUrl: 'https://drive.google.com/open?id=1mtwjG25NRIq1-nUHg-Tc5Y8Q0Uz2X1_1&usp=drive_copy' },
    ],
  },
];

const retryWrite = async <T>(fn: () => Promise<T>, attempts = 4): Promise<T> => {
  let lastError: unknown;
  for (let attempt = 0; attempt < attempts; attempt++) {
    try {
      return await fn();
    } catch (error) {
      lastError = error;
      const code = (error as { code?: string } | null)?.code;
      if (code !== 'P2034') throw error;
      await new Promise((resolve) => setTimeout(resolve, 250 * (attempt + 1)));
    }
  }
  throw lastError;
};

export const seedCourses = async (prisma: PrismaClient) => {
  console.log('Seeding courses...');

  for (const courseDef of courses) {
    const { topics, ...courseData } = courseDef;

    let course = await prisma.course.findFirst({ where: { slug: courseData.slug } });
    if (!course && courseData.code) {
      course = await prisma.course.findFirst({ where: { code: courseData.code } });
    }

    if (course) {
      course = await retryWrite(() =>
        prisma.course.update({
          where: { id: course.id },
          data: {
            title: courseData.title,
            slug: courseData.slug,
            code: courseData.code,
            color: courseData.color,
            description: courseData.description,
          },
        }),
      );
    } else {
      course = await retryWrite(() =>
        prisma.course.create({
          data: {
            title: courseData.title,
            slug: courseData.slug,
            code: courseData.code,
            color: courseData.color,
            description: courseData.description,
          },
        }),
      );
    }

    console.log(`  ✓ Course: ${course.title}`);

    for (let i = 0; i < topics.length; i++) {
      const topic = topics[i];
      const topicTitle = typeof topic === 'string' ? topic : topic.title;
      const video = normalizeVideoUrl(typeof topic === 'string' ? undefined : topic.videoUrl);

      let mod = await prisma.module.findFirst({
        where: { courseId: course.id, title: topicTitle },
      });

      if (!mod) {
        mod = await retryWrite(() =>
          prisma.module.create({
            data: { title: topicTitle, order: i, courseId: course.id },
          }),
        );
        console.log(`    + Module: ${topicTitle}`);
      } else {
        await retryWrite(() =>
          prisma.module.update({
            where: { id: mod.id },
            data: { order: i },
          }),
        );
      }

      const existingLesson = await prisma.lesson.findFirst({
        where: { moduleId: mod.id, title: topicTitle },
      });

      if (!existingLesson) {
        await retryWrite(() =>
          prisma.lesson.create({
            data: {
              title: topicTitle,
              order: 0,
              moduleId: mod.id,
              duration: 15,
              isPublished: true,
              videoUrl: video.url ?? undefined,
              videoProvider: video.provider,
            },
          }),
        );
        console.log(`      + Lesson: ${topicTitle}`);
      } else {
        await retryWrite(() =>
          prisma.lesson.update({
            where: { id: existingLesson.id },
            data: {
              order: 0,
              duration: existingLesson.duration || 15,
              isPublished: true,
              videoUrl: video.url ?? existingLesson.videoUrl,
              videoProvider: video.url ? video.provider : existingLesson.videoProvider,
            },
          }),
        );
      }
    }
  }

  console.log('Course seeding complete.');
};
