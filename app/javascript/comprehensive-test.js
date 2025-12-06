import LatexGenerator from './LatexGenerator.js';

/**
 * Comprehensive Test Suite for LaTeX Generator
 * Tests all functionality with edge cases and validation
 */

class LatexGeneratorTest {
  constructor() {
    this.generator = new LatexGenerator();
    this.testsPassed = 0;
    this.testsTotal = 0;
  }

  /**
   * Run all tests
   */
  runAllTests() {
    console.log('🧪 Running LaTeX Generator Comprehensive Test Suite\n');
    
    this.testBasicGeneration();
    this.testEmptyData();
    this.testSpecialCharacters();
    this.testDateFormatting();
    this.testCurrentPositions();
    this.testBulletPointsHandling();
    this.testMissingFields();
    this.testComplexData();

    this.printResults();
  }

  /**
   * Test basic LaTeX generation
   */
  testBasicGeneration() {
    console.log('📝 Test 1: Basic LaTeX Generation');
    
    const testData = {
      personalInfo: {
        fullName: 'John Doe',
        email: 'john@example.com',
        phone: '+1 555 123 4567',
        location: 'New York, USA'
      },
      educationList: [{
        institution: 'Harvard University',
        location: 'Cambridge, USA',
        startMonth: '09',
        startYear: '2020',
        endMonth: '05',
        endYear: '2024',
        programName: 'Computer Science',
        programType: 'Bachelor of Science',
        gpa: 'GPA: 3.9/4.0',
        bulletPoints: ['Top 5% of class'],
        isCurrent: false
      }],
      experienceList: [],
      activitiesList: []
    };

    const result = this.generator.generateLatex(testData);
    
    this.assert(result.includes('\\textbf{\\Huge \\scshape John Doe}'), 'Should include formatted name');
    this.assert(result.includes('\\href{mailto:john@example.com}'), 'Should include email link');
    this.assert(result.includes('Computer Science -- Harvard University'), 'Should include education');
    this.assert(result.includes('\\resumeItem{Top 5\\% of class}'), 'Should escape % character');
    
    console.log('✅ Basic generation test passed\n');
  }

  /**
   * Test handling of empty data
   */
  testEmptyData() {
    console.log('📝 Test 2: Empty Data Handling');
    
    const emptyData = {
      personalInfo: { fullName: '', email: '', phone: '', location: '' },
      educationList: [],
      experienceList: [],
      activitiesList: []
    };

    const result = this.generator.generateLatex(emptyData);
    
    this.assert(result.includes('\\textbf{\\Huge \\scshape Your Name}'), 'Should use default name');
    this.assert(!result.includes('\\section{Education}'), 'Should not include empty education section');
    this.assert(!result.includes('\\section{Work Experience}'), 'Should not include empty experience section');
    this.assert(!result.includes('\\section{Extracurricular Activities}'), 'Should not include empty activities section');
    
    console.log('✅ Empty data handling test passed\n');
  }

  /**
   * Test special character escaping
   */
  testSpecialCharacters() {
    console.log('📝 Test 3: Special Character Escaping');
    
    const testData = {
      personalInfo: {
        fullName: 'John & Jane Doe',
        email: 'test@example.com',
        phone: '+1 555 123 4567',
        location: 'New York, USA'
      },
      educationList: [{
        institution: 'University of California & Berkeley',
        programName: 'Computer Science & Mathematics',
        programType: 'Bachelor\'s Degree',
        bulletPoints: ['Achieved 95% in final exam', 'Used C++ & Python'],
        startMonth: '09',
        startYear: '2020',
        isCurrent: false
      }],
      experienceList: [],
      activitiesList: []
    };

    const result = this.generator.generateLatex(testData);
    
    this.assert(result.includes('John \\& Jane Doe'), 'Should escape & in name');
    this.assert(result.includes('University of California \\& Berkeley'), 'Should escape & in institution');
    this.assert(result.includes('95\\%'), 'Should escape % in bullet points');
    this.assert(result.includes('C++'), 'Should handle ++ correctly');
    
    console.log('✅ Special character escaping test passed\n');
  }

  /**
   * Test date formatting
   */
  testDateFormatting() {
    console.log('📝 Test 4: Date Formatting');
    
    const testData = {
      personalInfo: { fullName: 'Test User', email: '', phone: '', location: '' },
      educationList: [{
        institution: 'Test University',
        startMonth: '01',
        startYear: '2020',
        endMonth: '12',
        endYear: '2023',
        programName: 'Test Program',
        isCurrent: false
      }],
      experienceList: [{
        jobTitle: 'Test Job',
        company: 'Test Company',
        startMonth: '06',
        startYear: '2021',
        endMonth: '08',
        endYear: '2021',
        isCurrent: false
      }],
      activitiesList: []
    };

    const result = this.generator.generateLatex(testData);
    
    this.assert(result.includes('Jan 2020 -- Dec 2023'), 'Should format date range correctly');
    this.assert(result.includes('Jun 2021 -- Aug 2021'), 'Should format experience dates correctly');
    
    console.log('✅ Date formatting test passed\n');
  }

  /**
   * Test current positions handling
   */
  testCurrentPositions() {
    console.log('📝 Test 5: Current Positions Handling');
    
    const testData = {
      personalInfo: { fullName: 'Test User', email: '', phone: '', location: '' },
      educationList: [{
        institution: 'Current University',
        startMonth: '09',
        startYear: '2023',
        programName: 'Ongoing Degree',
        isCurrent: true
      }],
      experienceList: [{
        jobTitle: 'Current Job',
        company: 'Current Company',
        startMonth: '01',
        startYear: '2024',
        isCurrent: true
      }],
      activitiesList: [{
        organization: 'Current Club',
        startMonth: '03',
        startYear: '2024',
        isCurrent: true
      }]
    };

    const result = this.generator.generateLatex(testData);
    
    this.assert(result.includes('Sep 2023 -- Present'), 'Should show "Present" for current education');
    this.assert(result.includes('Jan 2024 -- Present'), 'Should show "Present" for current job');
    this.assert(result.includes('Mar 2024 -- Present'), 'Should show "Present" for current activity');
    
    console.log('✅ Current positions handling test passed\n');
  }

  /**
   * Test bullet points handling
   */
  testBulletPointsHandling() {
    console.log('📝 Test 6: Bullet Points Handling');
    
    const testData = {
      personalInfo: { fullName: 'Test User', email: '', phone: '', location: '' },
      educationList: [{
        institution: 'Test University',
        programName: 'Test Program',
        bulletPoints: ['First achievement', '', 'Second achievement', '   ', 'Third achievement'],
        startMonth: '09',
        startYear: '2020',
        isCurrent: false
      }],
      experienceList: [],
      activitiesList: []
    };

    const result = this.generator.generateLatex(testData);
    
    this.assert(result.includes('\\resumeItem{First achievement}'), 'Should include first bullet point');
    this.assert(result.includes('\\resumeItem{Second achievement}'), 'Should include second bullet point');
    this.assert(result.includes('\\resumeItem{Third achievement}'), 'Should include third bullet point');
    this.assert(!result.includes('\\resumeItem{}'), 'Should not include empty bullet points');
    
    console.log('✅ Bullet points handling test passed\n');
  }

  /**
   * Test missing fields handling
   */
  testMissingFields() {
    console.log('📝 Test 7: Missing Fields Handling');
    
    const testData = {
      personalInfo: { fullName: 'Test User' }, // Missing email, phone, location
      educationList: [{
        institution: 'Test University',
        // Missing most fields
        startMonth: '09',
        startYear: '2020'
      }],
      experienceList: [{
        jobTitle: 'Test Job',
        // Missing company and other fields
      }],
      activitiesList: [{
        organization: 'Test Org'
        // Missing role and dates
      }]
    };

    const result = this.generator.generateLatex(testData);
    
    this.assert(result.includes('Test User'), 'Should handle missing personal info fields');
    this.assert(result.includes('Test University'), 'Should handle partial education data');
    
    console.log('✅ Missing fields handling test passed\n');
  }

  /**
   * Test complex realistic data
   */
  testComplexData() {
    console.log('📝 Test 8: Complex Realistic Data');
    
    const complexData = {
      personalInfo: {
        fullName: 'Alexander Johnson-Smith',
        email: 'a.johnson-smith@university.edu',
        phone: '+44 20 7946 0958',
        location: 'London, United Kingdom'
      },
      educationList: [
        {
          institution: 'University of Oxford',
          location: 'Oxford, UK',
          startMonth: '10',
          startYear: '2020',
          endMonth: '06',
          endYear: '2024',
          programName: 'Philosophy, Politics & Economics',
          programType: 'Bachelor of Arts',
          gpa: 'First Class Honours (Top 2%)',
          bulletPoints: [
            'Thesis: "The Impact of AI on Modern Economic Theory" (Distinction)',
            'President of Oxford Debate Society (2022-2023)',
            'Scholarship recipient: Rhodes Scholar finalist'
          ],
          isCurrent: false
        },
        {
          institution: 'London School of Economics',
          location: 'London, UK',
          startMonth: '09',
          startYear: '2024',
          programName: 'Financial Economics',
          programType: 'Master of Science',
          gpa: 'Current GPA: 85/100',
          bulletPoints: [
            'Specialization in Quantitative Finance & Risk Management'
          ],
          isCurrent: true
        }
      ],
      experienceList: [
        {
          jobTitle: 'Investment Banking Summer Analyst',
          company: 'Goldman Sachs',
          startMonth: '06',
          startYear: '2023',
          endMonth: '08',
          endYear: '2023',
          location: 'London, UK',
          companyDescription: 'Leading global investment banking, securities and investment management firm',
          bulletPoints: [
            'Executed M&A transactions worth $2.5B+ across TMT sector',
            'Built complex financial models for leveraged buyouts and IPO valuations',
            'Presented pitch materials to C-suite executives of Fortune 500 companies'
          ],
          isCurrent: false
        }
      ],
      activitiesList: [
        {
          organization: 'Oxford Investment Society',
          role: 'Vice President',
          startMonth: '01',
          startYear: '2022',
          endMonth: '12',
          endYear: '2023',
          bulletPoints: [
            'Managed £50,000 student-run investment fund with 15% annual returns',
            'Organized speaker series featuring 20+ industry professionals'
          ],
          isCurrent: false
        }
      ]
    };

    const result = this.generator.generateLatex(complexData);
    
    this.assert(result.includes('Alexander Johnson-Smith'), 'Should handle hyphenated names');
    this.assert(result.includes('Philosophy, Politics \\& Economics'), 'Should handle complex program names');
    this.assert(result.includes('£50,000'), 'Should handle currency symbols');
    this.assert(result.includes('\\$2.5B+'), 'Should escape dollar signs');
    
    console.log('✅ Complex realistic data test passed\n');
  }

  /**
   * Test assertion helper
   */
  assert(condition, message) {
    this.testsTotal++;
    if (condition) {
      this.testsPassed++;
      console.log(`   ✅ ${message}`);
    } else {
      console.log(`   ❌ ${message}`);
    }
  }

  /**
   * Print test results summary
   */
  printResults() {
    console.log('=' .repeat(60));
    console.log('🎯 TEST RESULTS SUMMARY');
    console.log('=' .repeat(60));
    console.log(`✅ Tests Passed: ${this.testsPassed}`);
    console.log(`❌ Tests Failed: ${this.testsTotal - this.testsPassed}`);
    console.log(`📊 Success Rate: ${((this.testsPassed / this.testsTotal) * 100).toFixed(1)}%`);
    
    if (this.testsPassed === this.testsTotal) {
      console.log('\n🎉 ALL TESTS PASSED! LaTeX Generator is working correctly.');
    } else {
      console.log('\n⚠️  Some tests failed. Please review the output above.');
    }
    console.log('=' .repeat(60));
  }
}

// Run the tests
const testSuite = new LatexGeneratorTest();
testSuite.runAllTests();

export default LatexGeneratorTest; 