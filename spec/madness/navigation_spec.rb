describe Navigation do
  subject { described_class.new docroot }

  before do
    config.reset
    config.path = 'spec/fixtures/nav'
  end

  describe '#links' do
    context 'with directories containing no visible files' do
      before { config.path = 'spec/fixtures/nav-tree' }

      it 'keeps them in regular navigation' do
        expect(subject.links.map(&:label)).to eq %w[Covered Manual Projects]
      end

      it 'prunes empty branches but keeps cover pages in tree navigation' do
        config.nav_tree = true

        expect(subject.tree.map(&:label)).to eq %w[Covered Manual]
        expect(subject.links).to eq subject.tree
      end

      it 'keeps the path to deeply nested exposed files' do
        config.nav_tree = true
        config.expose_extensions = 'txt'
        nav = described_class.new "#{docroot}/Projects"

        expect(nav.links.map(&:label)).to eq ['Output']
        expect(nav.links.first.children.map(&:label)).to eq ['report.txt']
      end
    end

    it 'returns an array of links' do
      expect(subject.links).to be_an Array
    end

    it 'returns the array sorted alphabetically, directories first' do
      expect(subject.links.map(&:label)).to eq [
        'Folder', 'Folder-Dash', 'Folder Space',
        'File-Dash', 'File Space', 'XFile'
      ]
    end

    it 'sets proper link properties for folders' do
      link = subject.links.first

      expect(link.label).to eq 'Folder'
      expect(link.href).to eq '/Folder'
      expect(link.type).to eq :dir
    end

    it 'sets proper link properties for files' do
      link = subject.links.last

      expect(link.label).to eq 'XFile'
      expect(link.href).to eq '/XFile'
      expect(link.type).to eq :file
    end

    it 'omits _folders' do
      result = subject.links.select { |f| f.label[0] == '_' }
      expect(result.count).to eq 0
    end

    context 'when config.sort_order = mixed' do
      before { config.sort_order = 'mixed' }

      it 'returns the array sorted alphabetically regardless of type' do
        expect(subject.links.map(&:label)).to eq [
          'File Space', 'File-Dash', 'Folder',
          'Folder Space', 'Folder-Dash', 'XFile'
        ]
      end
    end

    context 'when config.sort_order = mixed and with numbered items' do
      before do
        config.sort_order = 'mixed'
        config.path = 'spec/fixtures/nav-sorted'
      end

      it 'returns the array sorted alphabetically while obeying numeric markers' do
        expect(subject.links.map(&:label)).to eq [
          'Introduction', 'Getting Started', 'Getting Help', 'Legal'
        ]
      end
    end
  end

  describe '#tree?' do
    it 'defaults to false' do
      expect(subject.tree?).to be false
    end

    context 'when config.nav_tree is true' do
      before { config.nav_tree = true }

      it 'returns true' do
        expect(subject.tree?).to be true
      end
    end
  end

  describe '#tree' do
    before { config.nav_tree = true }

    it 'returns the full docroot tree regardless of which dir was passed' do
      subject = described_class.new "#{docroot}/Folder"
      labels = subject.tree.map(&:label)

      expect(labels).to include('Folder', 'XFile')
    end

    it 'attaches recursive children to folders' do
      folder = subject.tree.find { |i| i.label == 'Folder' }

      expect(folder.children.map(&:label)).to eq ['Nested']
    end
  end

  describe '#current_path' do
    it 'returns the dir the navigation was built for' do
      subject = described_class.new "#{docroot}/Folder"
      expect(subject.current_path).to eq "#{docroot}/Folder"
    end
  end

  describe '#caption' do
    context 'with docroot' do
      it "sets caption to 'Index'" do
        expect(subject.caption).to eq 'Index'
      end
    end

    context 'with an inner folder' do
      subject { described_class.new "#{docroot}/Folder" }

      it 'sets a caption' do
        expect(subject.caption).to eq 'Folder'
      end
    end

    context 'with an inner folder and a sorting marker' do
      subject { described_class.new "#{docroot}/Sorting/2. A Folder" }

      it 'sets a caption without the marker' do
        expect(subject.caption).to eq 'A Folder'
      end
    end
  end
end
